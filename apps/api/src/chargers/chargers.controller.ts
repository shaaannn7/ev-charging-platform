import {
  BadRequestException,
  Controller,
  Delete,
  Get,
  HttpCode,
  Inject,
  NotFoundException,
  Param,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { Pool } from 'pg';
import { z } from 'zod';
import { ChargersService } from './chargers.service.js';
import { JwtAuthGuard, type AuthRequest } from '../common/guards.js';
import { PG_POOL } from '../infra.module.js';

const uuidSchema = z.string().uuid();

@ApiTags('chargers')
@Controller('chargers')
export class ChargersController {
  constructor(private readonly chargers: ChargersService) {}

  @Get('nearby')
  @ApiOperation({ summary: 'Find nearby stations using PostGIS ST_DWithin + GiST' })
  async nearby(@Query() query: Record<string, unknown>, @Req() req: AuthRequest) {
    const res = await this.chargers.findNearby(query);
    return { data: res.items, meta: res.meta, requestId: req.requestId ?? 'unknown' };
  }

  @Get('search')
  @ApiOperation({ summary: 'Manual text/city station search (GPS-denied fallback)' })
  async search(@Query() query: Record<string, unknown>, @Req() req: AuthRequest) {
    const res = await this.chargers.search(query);
    return { data: res.items, meta: res.meta, requestId: req.requestId ?? 'unknown' };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get canonical station details with provenance & access rules' })
  async byId(@Param('id') id: string, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    return { data: await this.chargers.getById(id), meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get(':id/connectors')
  @ApiOperation({ summary: 'List EVSEs and connectors for a station' })
  async connectors(@Param('id') id: string, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    return { data: await this.chargers.getConnectors(id), meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get(':id/availability')
  @ApiOperation({ summary: 'Get availability & freshness per EVSE (never maps UNKNOWN -> AVAILABLE)' })
  async availability(@Param('id') id: string, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    return { data: await this.chargers.getAvailability(id), meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get(':id/tariffs')
  @ApiOperation({ summary: 'Get active tariffs with provenance' })
  async tariffs(@Param('id') id: string, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    return { data: await this.chargers.getTariffs(id), meta: {}, requestId: req.requestId ?? 'unknown' };
  }
}

@ApiTags('saved-stations')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('saved-stations')
export class SavedStationsController {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  @Get()
  @ApiOperation({ summary: 'List authenticated user saved stations' })
  async list(@Req() req: AuthRequest) {
    const res = await this.pool.query(
      `SELECT cs.id, cs.name, cs.address, cs.city, cs.latitude, cs.longitude,
              cs.service_type, cs.access_type, cs.source_type, cs.freshness_status,
              ss.created_at AS saved_at
       FROM saved_stations ss
       JOIN charging_stations cs ON cs.id = ss.station_id
       WHERE ss.user_id = $1 AND cs.deleted_at IS NULL
       ORDER BY ss.created_at DESC`,
      [req.user!.sub],
    );
    return { data: res.rows, meta: { total: res.rowCount ?? 0 }, requestId: req.requestId ?? 'unknown' };
  }

  @Post(':id')
  @HttpCode(200)
  @ApiOperation({ summary: 'Save a station' })
  async save(@Param('id') id: string, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    const exists = await this.pool.query(`SELECT id FROM charging_stations WHERE id = $1 AND deleted_at IS NULL`, [id]);
    if (!exists.rowCount) throw new NotFoundException({ code: 'STATION_NOT_FOUND', message: 'Station not found.' });
    await this.pool.query(
      `INSERT INTO saved_stations (user_id, station_id) VALUES ($1, $2) ON CONFLICT DO NOTHING`,
      [req.user!.sub, id],
    );
    return { data: { saved: true, stationId: id }, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Remove saved station' })
  async remove(@Param('id') id: string, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    await this.pool.query(`DELETE FROM saved_stations WHERE user_id = $1 AND station_id = $2`, [req.user!.sub, id]);
    return { data: { saved: false, stationId: id }, meta: {}, requestId: req.requestId ?? 'unknown' };
  }
}
