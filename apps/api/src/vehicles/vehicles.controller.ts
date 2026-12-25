import { Controller, Get, Inject, NotFoundException, Param, Query, Req, BadRequestException } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import type { Pool } from 'pg';
import { z } from 'zod';
import { PG_POOL } from '../infra.module.js';
import type { AuthRequest } from '../common/guards.js';

const uuidSchema = z.string().uuid();

@ApiTags('vehicles')
@Controller('vehicles')
export class VehiclesController {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  @Get('manufacturers')
  @ApiOperation({ summary: 'List EV manufacturers' })
  async manufacturers(@Req() req: AuthRequest) {
    const res = await this.pool.query(`SELECT id, slug, name, country_code FROM manufacturers ORDER BY name ASC`);
    return { data: res.rows, meta: { total: res.rowCount ?? 0 }, requestId: req.requestId ?? 'unknown' };
  }

  @Get('models')
  @ApiOperation({ summary: 'List EV models (optional manufacturerId or category filter)' })
  async models(
    @Query('manufacturerId') manufacturerId: string | undefined,
    @Query('category') category: string | undefined,
    @Req() req: AuthRequest,
  ) {
    if (manufacturerId && !uuidSchema.safeParse(manufacturerId).success) {
      throw new BadRequestException({ code: 'INVALID_ID', message: 'manufacturerId must be a UUID.' });
    }
    const res = await this.pool.query(
      `SELECT mo.id, mo.manufacturer_id, m.name AS manufacturer_name, mo.slug, mo.name, mo.category
       FROM vehicle_models mo
       JOIN manufacturers m ON m.id = mo.manufacturer_id
       WHERE ($1::uuid IS NULL OR mo.manufacturer_id = $1::uuid)
         AND ($2::text IS NULL OR mo.category::text = $2::text)
       ORDER BY m.name ASC, mo.name ASC`,
      [manufacturerId ?? null, category ?? null],
    );
    return { data: res.rows, meta: { total: res.rowCount ?? 0 }, requestId: req.requestId ?? 'unknown' };
  }

  @Get('variants')
  @ApiOperation({ summary: 'List EV variants linked to vehicle specs' })
  async variants(@Query('modelId') modelId: string | undefined, @Req() req: AuthRequest) {
    if (modelId && !uuidSchema.safeParse(modelId).success) {
      throw new BadRequestException({ code: 'INVALID_ID', message: 'modelId must be a UUID.' });
    }
    const res = await this.pool.query(
      `SELECT vv.id AS variant_id, v.id AS vehicle_id, vv.model_id, mo.name AS model_name,
              m.name AS manufacturer_name, vv.name AS variant_name, vv.model_year,
              v.category, v.service_type, v.spec_status, v.source_type, v.freshness_status
       FROM vehicle_variants vv
       JOIN vehicles v ON v.variant_id = vv.id
       JOIN vehicle_models mo ON mo.id = vv.model_id
       JOIN manufacturers m ON m.id = mo.manufacturer_id
       WHERE v.deleted_at IS NULL
         AND ($1::uuid IS NULL OR vv.model_id = $1::uuid)
       ORDER BY m.name ASC, mo.name ASC, vv.model_year DESC NULLS LAST`,
      [modelId ?? null],
    );
    return { data: res.rows, meta: { total: res.rowCount ?? 0 }, requestId: req.requestId ?? 'unknown' };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get vehicle spec detail with provenance' })
  async getVehicle(@Param('id') id: string, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    const res = await this.pool.query(
      `SELECT v.*, vv.name AS variant_name, vv.model_year, mo.name AS model_name, m.name AS manufacturer_name
       FROM vehicles v
       JOIN vehicle_variants vv ON vv.id = v.variant_id
       JOIN vehicle_models mo ON mo.id = vv.model_id
       JOIN manufacturers m ON m.id = mo.manufacturer_id
       WHERE v.id = $1 AND v.deleted_at IS NULL`,
      [id],
    );
    if (!res.rows[0]) throw new NotFoundException({ code: 'VEHICLE_NOT_FOUND', message: 'Vehicle not found.' });
    return { data: res.rows[0], meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get(':id/connectors')
  @ApiOperation({ summary: 'Get connectors supported by a vehicle' })
  async getConnectors(@Param('id') id: string, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    const res = await this.pool.query(
      `SELECT vc.id, cs.code, cs.display_name, cs.standard_ref, vc.mode,
              vc.max_power_kw, vc.requires_adapter, vc.requires_portable_charger, vc.protocol, vc.notes
       FROM vehicle_connectors vc
       JOIN connector_standards cs ON cs.id = vc.connector_standard_id
       WHERE vc.vehicle_id = $1
       ORDER BY vc.mode DESC, vc.max_power_kw DESC`,
      [id],
    );
    return { data: res.rows, meta: { total: res.rowCount ?? 0 }, requestId: req.requestId ?? 'unknown' };
  }
}
