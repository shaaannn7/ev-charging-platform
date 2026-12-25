import {
  BadRequestException,
  Body,
  Controller,
  Get,
  Inject,
  Param,
  Patch,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { Pool } from 'pg';
import { z } from 'zod';
import { JwtAuthGuard, Roles, RolesGuard, type AuthRequest } from '../common/guards.js';
import { PG_POOL } from '../infra.module.js';
import { parsePagination } from '../common/pagination.js';

const uuidSchema = z.string().uuid();

const moderateSchema = z.object({
  decision: z.enum(['APPROVED', 'REJECTED', 'DUPLICATE_FLAGGED']),
  notes: z.string().max(500).optional(),
  markStationFreshnessUserReported: z.boolean().optional(),
});

const mergeSchema = z.object({
  candidateId: z.string().uuid(),
  decision: z.enum(['MERGED', 'REJECTED_SEPARATE', 'DEFERRED']),
  notes: z.string().max(500).optional(),
});

@ApiTags('admin')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('MODERATOR', 'ADMIN', 'SUPER_ADMIN')
@Controller('admin')
export class AdminController {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  @Get('dashboard')
  @ApiOperation({ summary: 'Real-data admin KPIs (zero mock stats)' })
  async dashboard(@Req() req: AuthRequest) {
    const res = await this.pool.query(`
      SELECT
        (SELECT COUNT(*)::int FROM users WHERE deleted_at IS NULL) AS total_users,
        (SELECT COUNT(*)::int FROM charging_stations WHERE deleted_at IS NULL) AS total_stations,
        (SELECT COUNT(*)::int FROM charging_stations WHERE deleted_at IS NULL AND verified_at IS NOT NULL) AS verified_stations,
        (SELECT COUNT(*)::int FROM operators WHERE is_active = true) AS active_operators,
        (SELECT COUNT(*)::int FROM connectors WHERE deleted_at IS NULL) AS total_connectors,
        (SELECT COUNT(*)::int FROM user_reports WHERE status = 'PENDING') AS pending_reports,
        (SELECT COUNT(*)::int FROM provider_sync_logs WHERE status = 'FAILED') AS failed_syncs,
        (SELECT COUNT(*)::int FROM station_merge_candidates WHERE status = 'PENDING') AS pending_merges
    `);
    const freshness = await this.pool.query(
      `SELECT freshness_status::text AS status, COUNT(*)::int AS count
       FROM charging_stations WHERE deleted_at IS NULL
       GROUP BY freshness_status`,
    );
    const pilots = await this.pool.query(
      `SELECT pr.slug, pr.name, COUNT(cs.id)::int AS station_count
       FROM pilot_regions pr
       LEFT JOIN charging_stations cs ON cs.pilot_region_id = pr.id AND cs.deleted_at IS NULL
       GROUP BY pr.id ORDER BY pr.name`,
    );
    return {
      data: {
        counts: res.rows[0],
        freshnessBreakdown: freshness.rows,
        pilotDensity: pilots.rows,
      },
      meta: {},
      requestId: req.requestId ?? 'unknown',
    };
  }

  @Get('stations')
  @ApiOperation({ summary: 'List canonical stations for admin management' })
  async stations(@Query() query: Record<string, unknown>, @Req() req: AuthRequest) {
    const { page, limit, offset } = parsePagination(query.page, query.limit, 25, 100);
    const res = await this.pool.query(
      `SELECT cs.id, cs.name, cs.city, cs.state, cs.service_type, cs.access_type,
              cs.source_type, cs.source_name, cs.verified_at, cs.freshness_status,
              cs.qualitative_reliability, cs.is_active, o.name AS operator_name
       FROM charging_stations cs
       LEFT JOIN operators o ON o.id = cs.operator_id
       WHERE cs.deleted_at IS NULL
       ORDER BY cs.created_at DESC
       LIMIT $1 OFFSET $2`,
      [limit, offset],
    );
    return { data: res.rows, meta: { page, limit }, requestId: req.requestId ?? 'unknown' };
  }

  @Get('stations/merge')
  @Roles('ADMIN', 'SUPER_ADMIN')
  @ApiOperation({ summary: 'List station dedup merge queue' })
  async mergeQueue(@Req() req: AuthRequest) {
    const res = await this.pool.query(
      `SELECT mc.id, mc.distance_meters, mc.signals_json, mc.status, mc.notes, mc.created_at,
              sa.id AS station_a_id, sa.name AS station_a_name, sa.city AS station_a_city,
              sb.id AS station_b_id, sb.name AS station_b_name, sb.city AS station_b_city
       FROM station_merge_candidates mc
       JOIN charging_stations sa ON sa.id = mc.station_a_id
       JOIN charging_stations sb ON sb.id = mc.station_b_id
       ORDER BY mc.created_at DESC
       LIMIT 100`,
    );
    return { data: res.rows, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Post('stations/merge')
  @Roles('ADMIN', 'SUPER_ADMIN')
  @ApiOperation({ summary: 'Resolve a merge candidate (never auto-merged)' })
  async resolveMerge(@Body() body: unknown, @Req() req: AuthRequest) {
    const parsed = mergeSchema.safeParse(body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Invalid merge payload.' });
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      const res = await client.query<{ station_a_id: string; station_b_id: string }>(
        `UPDATE station_merge_candidates
         SET status = $2::merge_candidate_status, reviewed_by = $3, reviewed_at = now(), notes = $4
         WHERE id = $1
         RETURNING station_a_id, station_b_id`,
        [parsed.data.candidateId, parsed.data.decision, req.user!.sub, parsed.data.notes ?? null],
      );
      if (parsed.data.decision === 'MERGED' && res.rows[0]) {
        await client.query(`UPDATE charging_stations SET deleted_at = now(), is_active = false WHERE id = $1`, [
          res.rows[0].station_b_id,
        ]);
      }
      await client.query(
        `INSERT INTO audit_logs (actor_user_id, action, entity_type, entity_id, request_id, metadata_json)
         VALUES ($1, 'MERGE_DECISION', 'station_merge_candidate', $2, $3, $4::jsonb)`,
        [req.user!.sub, parsed.data.candidateId, req.requestId ?? null, JSON.stringify({ decision: parsed.data.decision })],
      );
      await client.query('COMMIT');
      return { data: { resolved: true, decision: parsed.data.decision }, meta: {}, requestId: req.requestId ?? 'unknown' };
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  }

  @Get('vehicles')
  @ApiOperation({ summary: 'List vehicles with spec verification status' })
  async vehicles(@Req() req: AuthRequest) {
    const res = await this.pool.query(
      `SELECT v.id, m.name AS make, mo.name AS model, vv.name AS variant, vv.model_year,
              v.category, v.service_type, v.spec_status, v.source_type, v.verified_at
       FROM vehicles v
       JOIN vehicle_variants vv ON vv.id = v.variant_id
       JOIN vehicle_models mo ON mo.id = vv.model_id
       JOIN manufacturers m ON m.id = mo.manufacturer_id
       ORDER BY v.spec_status ASC, m.name ASC`,
    );
    return { data: res.rows, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get('operators')
  @ApiOperation({ summary: 'List operators & health (credentials NEVER exposed)' })
  async operators(@Req() req: AuthRequest) {
    const res = await this.pool.query(
      `SELECT o.id, o.provider_key, o.name, o.is_sandbox, o.protocol, o.is_active,
              ph.circuit_state, ph.consecutive_failures, ph.last_success_at, ph.last_failure_at,
              iset.polling_interval_seconds, iset.rate_limit_rpm, iset.raw_payload_storage_allowed,
              EXISTS(SELECT 1 FROM provider_credentials pc WHERE pc.operator_id = o.id) AS has_credentials
       FROM operators o
       LEFT JOIN provider_health ph ON ph.operator_id = o.id
       LEFT JOIN integration_settings iset ON iset.operator_id = o.id
       ORDER BY o.name ASC`,
    );
    return { data: res.rows, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get('reports')
  @ApiOperation({ summary: 'List community reports awaiting moderation' })
  async reports(@Query('status') status: string | undefined, @Req() req: AuthRequest) {
    const res = await this.pool.query(
      `SELECT ur.id, ur.station_id, cs.name AS station_name, ur.category, ur.description,
              ur.status, ur.created_at,
              COALESCE(
                (SELECT json_agg(json_build_object('id', re.id, 'mimeType', re.mime_type, 'sizeBytes', re.size_bytes, 'exifStripped', re.exif_stripped))
                 FROM report_evidence re WHERE re.report_id = ur.id),
                '[]'::json
              ) AS evidence
       FROM user_reports ur
       JOIN charging_stations cs ON cs.id = ur.station_id
       WHERE ($1::text IS NULL OR ur.status::text = $1::text)
       ORDER BY ur.created_at DESC
       LIMIT 100`,
      [status || null],
    );
    return { data: res.rows, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Patch('reports/:id')
  @ApiOperation({ summary: 'Moderate a community report (updates station freshness + audit log)' })
  async moderate(@Param('id') id: string, @Body() body: unknown, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    const parsed = moderateSchema.safeParse(body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Invalid moderation payload.' });
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      const r = await client.query<{ station_id: string }>(
        `UPDATE user_reports SET status = $2::report_status, updated_at = now() WHERE id = $1 RETURNING station_id`,
        [id, parsed.data.decision],
      );
      if (!r.rowCount) throw new BadRequestException({ code: 'REPORT_NOT_FOUND', message: 'Report not found.' });
      await client.query(
        `INSERT INTO report_moderation (report_id, moderator_id, decision, notes) VALUES ($1, $2, $3::report_status, $4)`,
        [id, req.user!.sub, parsed.data.decision, parsed.data.notes ?? null],
      );
      if (parsed.data.decision === 'APPROVED') {
        await client.query(
          `UPDATE charging_stations
           SET freshness_status = 'USER_REPORTED',
               qualitative_reliability = 'COMMUNITY_REVIEWED',
               updated_at = now()
           WHERE id = $1`,
          [r.rows[0]!.station_id],
        );
      }
      await client.query(
        `INSERT INTO audit_logs (actor_user_id, action, entity_type, entity_id, request_id, metadata_json)
         VALUES ($1, 'REPORT_MODERATED', 'user_report', $2, $3, $4::jsonb)`,
        [req.user!.sub, id, req.requestId ?? null, JSON.stringify({ decision: parsed.data.decision })],
      );
      await client.query('COMMIT');
      return { data: { id, decision: parsed.data.decision }, meta: {}, requestId: req.requestId ?? 'unknown' };
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  }

  @Get('integrations')
  @Roles('ADMIN', 'SUPER_ADMIN')
  @ApiOperation({ summary: 'List integration settings (no secrets)' })
  async integrations(@Req() req: AuthRequest) {
    const res = await this.pool.query(
      `SELECT o.provider_key, o.name, o.is_sandbox, iset.polling_interval_seconds,
              iset.rate_limit_rpm, iset.raw_payload_storage_allowed, iset.enabled
       FROM integration_settings iset
       JOIN operators o ON o.id = iset.operator_id
       ORDER BY o.provider_key`,
    );
    return { data: res.rows, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get('sync-logs')
  @ApiOperation({ summary: 'List recent provider sync logs' })
  async syncLogs(@Req() req: AuthRequest) {
    const res = await this.pool.query(
      `SELECT l.id, o.provider_key, l.job_type, l.started_at, l.finished_at,
              l.records_received, l.records_processed, l.records_rejected, l.status, l.error_summary
       FROM provider_sync_logs l
       JOIN operators o ON o.id = l.operator_id
       ORDER BY l.started_at DESC
       LIMIT 100`,
    );
    return { data: res.rows, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get('pilot-regions')
  @ApiOperation({ summary: 'List pilot regions' })
  async pilotRegions(@Req() req: AuthRequest) {
    const res = await this.pool.query(`SELECT id, slug, name, region_type, is_active, notes FROM pilot_regions ORDER BY name`);
    return { data: res.rows, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get('audit-logs')
  @Roles('ADMIN', 'SUPER_ADMIN')
  @ApiOperation({ summary: 'List immutable audit logs' })
  async auditLogs(@Query() query: Record<string, unknown>, @Req() req: AuthRequest) {
    const { page, limit, offset } = parsePagination(query.page, query.limit, 50, 100);
    const res = await this.pool.query(
      `SELECT id, actor_user_id, action, entity_type, entity_id, request_id, metadata_json, created_at
       FROM audit_logs ORDER BY created_at DESC LIMIT $1 OFFSET $2`,
      [limit, offset],
    );
    return { data: res.rows, meta: { page, limit }, requestId: req.requestId ?? 'unknown' };
  }
}
