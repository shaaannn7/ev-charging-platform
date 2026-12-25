import crypto from 'node:crypto';
import {
  BadRequestException,
  Body,
  Controller,
  Get,
  HttpCode,
  Inject,
  NotFoundException,
  Param,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { Pool } from 'pg';
import { z } from 'zod';
import { JwtAuthGuard, type AuthRequest } from '../common/guards.js';
import { PG_POOL } from '../infra.module.js';
import { stripImageMetadata } from './exif-strip.js';

const uuidSchema = z.string().uuid();

const createReportSchema = z.object({
  category: z.enum([
    'NOT_WORKING',
    'OCCUPIED_ICED',
    'WRONG_CONNECTOR',
    'WRONG_TARIFF',
    'WRONG_LOCATION',
    'ACCESS_RESTRICTED',
    'DUPLICATE_STATION',
    'OTHER',
  ]),
  description: z.string().max(1000).optional(),
});

const uploadEvidenceSchema = z.object({
  base64Data: z.string().min(16).max(8_000_000),
});

const ticketSchema = z.object({
  stationId: z.string().uuid().optional(),
  subject: z.string().min(3).max(160),
  message: z.string().min(5).max(2000),
});

@ApiTags('reports')
@Controller()
export class CommunityController {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  @Get('chargers/:id/reports')
  @ApiOperation({ summary: 'List moderated/public community reports for a station' })
  async stationReports(@Param('id') id: string, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    const res = await this.pool.query(
      `SELECT ur.id, ur.category, ur.description, ur.status, ur.created_at,
              COALESCE(
                (SELECT json_agg(json_build_object('id', re.id, 'mimeType', re.mime_type, 'exifStripped', re.exif_stripped))
                 FROM report_evidence re WHERE re.report_id = ur.id),
                '[]'::json
              ) AS evidence
       FROM user_reports ur
       WHERE ur.station_id = $1 AND ur.status IN ('APPROVED', 'DUPLICATE_FLAGGED')
       ORDER BY ur.created_at DESC
       LIMIT 30`,
      [id],
    );
    return { data: res.rows, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Post('chargers/:id/reports')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Submit a community issue report (queued for moderation)' })
  async createReport(@Param('id') id: string, @Body() body: unknown, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    const parsed = createReportSchema.safeParse(body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Invalid report payload.', details: parsed.error.issues });
    const exists = await this.pool.query(`SELECT id FROM charging_stations WHERE id = $1 AND deleted_at IS NULL`, [id]);
    if (!exists.rowCount) throw new NotFoundException({ code: 'STATION_NOT_FOUND', message: 'Station not found.' });

    const res = await this.pool.query(
      `INSERT INTO user_reports (station_id, user_id, category, description, status)
       VALUES ($1, $2, $3::report_category, $4, 'PENDING')
       RETURNING id, station_id, category, description, status, created_at`,
      [id, req.user!.sub, parsed.data.category, parsed.data.description ?? null],
    );
    return { data: res.rows[0], meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Post('chargers/:id/reports/:reportId/evidence')
  @HttpCode(201)
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Upload photo evidence (magic-byte MIME check, <=5 MB, EXIF stripped)' })
  async uploadEvidence(
    @Param('id') stationId: string,
    @Param('reportId') reportId: string,
    @Body() body: unknown,
    @Req() req: AuthRequest,
  ) {
    if (!uuidSchema.safeParse(stationId).success || !uuidSchema.safeParse(reportId).success) {
      throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    }
    const parsed = uploadEvidenceSchema.safeParse(body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'base64Data required.' });

    const owns = await this.pool.query(
      `SELECT id FROM user_reports WHERE id = $1 AND station_id = $2 AND user_id = $3`,
      [reportId, stationId, req.user!.sub],
    );
    if (!owns.rowCount) throw new NotFoundException({ code: 'REPORT_NOT_FOUND', message: 'Report not found for user.' });

    const raw = Buffer.from(parsed.data.base64Data, 'base64');
    let stripped: { mime: string; cleaned: Buffer };
    try {
      stripped = stripImageMetadata(raw);
    } catch (err) {
      throw new BadRequestException({
        code: 'INVALID_EVIDENCE',
        message: err instanceof Error ? err.message : 'Unsupported or invalid image.',
      });
    }

    const ext = stripped.mime === 'image/jpeg' ? 'jpg' : stripped.mime === 'image/png' ? 'png' : 'webp';
    const objectKey = `evidence/${reportId}/${crypto.randomUUID()}.${ext}`;

    const res = await this.pool.query(
      `INSERT INTO report_evidence (report_id, object_key, mime_type, size_bytes, exif_stripped)
       VALUES ($1, $2, $3, $4, true)
       RETURNING id, object_key, mime_type, size_bytes, exif_stripped, created_at`,
      [reportId, objectKey, stripped.mime, stripped.cleaned.length],
    );
    return {
      data: { ...res.rows[0], originalBytes: raw.length, bytesRemoved: raw.length - stripped.cleaned.length },
      meta: {},
      requestId: req.requestId ?? 'unknown',
    };
  }

  @Get('users/me/reports')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'List authenticated user submitted reports' })
  async myReports(@Req() req: AuthRequest) {
    const res = await this.pool.query(
      `SELECT ur.id, ur.station_id, cs.name AS station_name, ur.category, ur.description, ur.status, ur.created_at
       FROM user_reports ur
       JOIN charging_stations cs ON cs.id = ur.station_id
       WHERE ur.user_id = $1
       ORDER BY ur.created_at DESC
       LIMIT 50`,
      [req.user!.sub],
    );
    return { data: res.rows, meta: {}, requestId: req.requestId ?? 'unknown' };
  }
}

@ApiTags('support')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('support/tickets')
export class SupportController {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  @Get()
  @ApiOperation({ summary: 'List current user support tickets' })
  async list(@Req() req: AuthRequest) {
    const res = await this.pool.query(
      `SELECT id, station_id, subject, message, status, created_at, updated_at
       FROM support_tickets WHERE user_id = $1 ORDER BY created_at DESC LIMIT 50`,
      [req.user!.sub],
    );
    return { data: res.rows, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Post()
  @ApiOperation({ summary: 'Create a support ticket' })
  async create(@Body() body: unknown, @Req() req: AuthRequest) {
    const parsed = ticketSchema.safeParse(body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'Invalid ticket payload.', details: parsed.error.issues });
    const res = await this.pool.query(
      `INSERT INTO support_tickets (user_id, station_id, subject, message)
       VALUES ($1, $2, $3, $4)
       RETURNING id, station_id, subject, message, status, created_at`,
      [req.user!.sub, parsed.data.stationId ?? null, parsed.data.subject, parsed.data.message],
    );
    return { data: res.rows[0], meta: {}, requestId: req.requestId ?? 'unknown' };
  }
}
