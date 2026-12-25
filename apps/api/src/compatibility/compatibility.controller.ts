import {
  BadRequestException,
  Body,
  Controller,
  Get,
  Inject,
  NotFoundException,
  Param,
  Post,
  Query,
  Req,
} from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import type { Pool } from 'pg';
import { z } from 'zod';
import {
  evaluateCompatibility,
  type ConnectorCompatibilityProfile,
  type VehicleCompatibilityProfile,
} from '@evplatform/compatibility';
import { PG_POOL } from '../infra.module.js';
import type { AuthRequest } from '../common/guards.js';

const uuidSchema = z.string().uuid();
const checkSchema = z.object({
  vehicleId: z.string().uuid(),
  stationId: z.string().uuid(),
});

@ApiTags('compatibility')
@Controller('compatibility')
export class CompatibilityController {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  private async loadVehicleProfile(vehicleId: string): Promise<VehicleCompatibilityProfile> {
    const vRes = await this.pool.query(
      `SELECT spec_status, service_type, ac_supported, dc_supported,
              max_ac_kw::double precision AS max_ac_kw,
              max_dc_kw::double precision AS max_dc_kw,
              voltage_min_v::double precision AS voltage_min_v,
              voltage_max_v::double precision AS voltage_max_v,
              swap_network_key, restrictions
       FROM vehicles WHERE id = $1 AND deleted_at IS NULL`,
      [vehicleId],
    );
    const v = vRes.rows[0];
    if (!v) throw new NotFoundException({ code: 'VEHICLE_NOT_FOUND', message: 'Vehicle not found.' });
    const cRes = await this.pool.query(
      `SELECT std.code AS standard, vc.mode, vc.max_power_kw::double precision AS max_power_kw,
              vc.requires_adapter, vc.requires_portable_charger
       FROM vehicle_connectors vc
       JOIN connector_standards std ON std.id = vc.connector_standard_id
       WHERE vc.vehicle_id = $1`,
      [vehicleId],
    );
    return {
      specStatus: v.spec_status,
      serviceType: v.service_type,
      acSupported: v.ac_supported,
      dcSupported: v.dc_supported,
      maxAcKw: v.max_ac_kw,
      maxDcKw: v.max_dc_kw,
      voltageMinV: v.voltage_min_v,
      voltageMaxV: v.voltage_max_v,
      swapNetworkKey: v.swap_network_key,
      restrictions: v.restrictions ?? [],
      connectors: cRes.rows,
    };
  }

  private async evaluateForStation(vehicleId: string, stationId: string) {
    const vehicle = await this.loadVehicleProfile(vehicleId);
    const stRes = await this.pool.query(
      `SELECT id, name, service_type, swap_network_key, access_type, access_notes
       FROM charging_stations WHERE id = $1 AND deleted_at IS NULL`,
      [stationId],
    );
    const st = stRes.rows[0];
    if (!st) throw new NotFoundException({ code: 'STATION_NOT_FOUND', message: 'Station not found.' });

    const connsRes = await this.pool.query(
      `SELECT c.id AS connector_id, std.code AS standard, c.mode,
              c.max_power_kw::double precision AS max_power_kw,
              c.voltage_min_v::double precision AS voltage_min_v,
              c.voltage_max_v::double precision AS voltage_max_v,
              c.requires_adapter, c.requires_portable_charger
       FROM evses e
       LEFT JOIN connectors c ON c.evse_id = e.id AND c.deleted_at IS NULL
       LEFT JOIN connector_standards std ON std.id = c.connector_standard_id
       WHERE e.station_id = $1 AND e.deleted_at IS NULL`,
      [stationId],
    );

    const results = (connsRes.rows.length ? connsRes.rows : [{}]).map((c) => {
      const profile: ConnectorCompatibilityProfile = {
        serviceType: st.service_type,
        standard: c.standard ?? null,
        mode: c.mode ?? null,
        maxPowerKw: c.max_power_kw ?? null,
        voltageMinV: c.voltage_min_v ?? null,
        voltageMaxV: c.voltage_max_v ?? null,
        requiresAdapter: Boolean(c.requires_adapter),
        requiresPortableCharger: Boolean(c.requires_portable_charger),
        swapNetworkKey: st.swap_network_key,
        accessType: st.access_type,
        accessNote: st.access_notes,
      };
      return {
        connectorId: c.connector_id ?? null,
        standard: c.standard ?? null,
        ...evaluateCompatibility(vehicle, profile),
      };
    });

    const rank = { COMPATIBLE: 3, CONDITIONAL: 2, UNKNOWN: 1, INCOMPATIBLE: 0 } as const;
    const best = results.reduce((acc, cur) => (rank[cur.status] > rank[acc.status] ? cur : acc), results[0]!);
    return { stationId, vehicleId, overallStatus: best.status, connectors: results };
  }

  @Post('check')
  @ApiOperation({ summary: 'Check compatibility between a vehicle and a station' })
  async check(@Body() body: unknown, @Req() req: AuthRequest) {
    const parsed = checkSchema.safeParse(body);
    if (!parsed.success) throw new BadRequestException({ code: 'VALIDATION_ERROR', message: 'vehicleId and stationId UUIDs required.' });
    return {
      data: await this.evaluateForStation(parsed.data.vehicleId, parsed.data.stationId),
      meta: {},
      requestId: req.requestId ?? 'unknown',
    };
  }

  @Get('vehicle/:id')
  @ApiOperation({ summary: 'Check a vehicle against nearby stations or a single stationId' })
  async forVehicle(@Param('id') id: string, @Query('stationId') stationId: string | undefined, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'UUID expected.' });
    if (stationId) {
      if (!uuidSchema.safeParse(stationId).success) throw new BadRequestException({ code: 'INVALID_ID', message: 'stationId UUID expected.' });
      return { data: await this.evaluateForStation(id, stationId), meta: {}, requestId: req.requestId ?? 'unknown' };
    }
    const profile = await this.loadVehicleProfile(id);
    return { data: profile, meta: {}, requestId: req.requestId ?? 'unknown' };
  }

  @Get('station/:id')
  @ApiOperation({ summary: 'Check compatibility for a station against vehicleId query param' })
  async forStation(@Param('id') id: string, @Query('vehicleId') vehicleId: string | undefined, @Req() req: AuthRequest) {
    if (!uuidSchema.safeParse(id).success || !vehicleId || !uuidSchema.safeParse(vehicleId).success) {
      throw new BadRequestException({ code: 'INVALID_ID', message: 'Station :id and vehicleId query UUIDs required.' });
    }
    return { data: await this.evaluateForStation(vehicleId, id), meta: {}, requestId: req.requestId ?? 'unknown' };
  }
}
