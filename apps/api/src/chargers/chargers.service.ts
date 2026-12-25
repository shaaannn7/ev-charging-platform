import { BadRequestException, Inject, Injectable, NotFoundException } from '@nestjs/common';
import type { Pool } from 'pg';
import { PG_POOL } from '../infra.module.js';
import { parsePagination, validateIndiaCoordinates } from '../common/pagination.js';

@Injectable()
export class ChargersService {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async findNearby(query: Record<string, unknown>) {
    const lat = Number(query.lat);
    const lng = Number(query.lng);
    const coordCheck = validateIndiaCoordinates(lat, lng);
    if (!coordCheck.ok) {
      throw new BadRequestException({ code: 'INVALID_COORDINATES', message: coordCheck.message });
    }
    const radiusKmRaw = Number(query.radiusKm ?? 10);
    const radiusMeters = Math.min(Math.max(Number.isFinite(radiusKmRaw) ? radiusKmRaw : 10, 0.5), 150) * 1000;
    const { page, limit, offset } = parsePagination(query.page, query.limit, 20, 50);

    const connector = typeof query.connector === 'string' && query.connector ? query.connector : null;
    const mode = query.mode === 'AC' || query.mode === 'DC' ? query.mode : null;
    const serviceType = query.serviceType === 'PLUG_IN' || query.serviceType === 'BATTERY_SWAP' ? query.serviceType : null;
    const minKw = query.minKw !== undefined && Number.isFinite(Number(query.minKw)) ? Number(query.minKw) : null;
    const availability = typeof query.availability === 'string' && query.availability ? query.availability : null;
    const freshness = typeof query.freshness === 'string' && query.freshness ? query.freshness : null;
    const operatorKey = typeof query.operator === 'string' && query.operator ? query.operator : null;

    const params: unknown[] = [lng, lat, radiusMeters, serviceType, freshness, operatorKey, connector, mode, minKw, availability, limit, offset];

    const sql = `
      WITH origin AS (
        SELECT ST_SetSRID(ST_MakePoint($1::double precision, $2::double precision), 4326)::geography AS pt
      )
      SELECT
        cs.id,
        cs.name,
        cs.address,
        cs.city,
        cs.state,
        cs.latitude,
        cs.longitude,
        cs.service_type,
        cs.swap_network_key,
        cs.access_type,
        cs.access_notes,
        cs.source_type,
        cs.source_name,
        cs.verified_at,
        cs.freshness_status,
        cs.qualitative_reliability,
        o.provider_key AS operator_key,
        o.name AS operator_name,
        o.is_sandbox AS operator_is_sandbox,
        ROUND(ST_Distance(cs.location, origin.pt)::numeric, 1)::double precision AS distance_meters,
        COALESCE(
          (
            SELECT json_agg(json_build_object(
              'connectorId', c.id,
              'standard', std.code,
              'mode', c.mode,
              'maxPowerKw', c.max_power_kw::double precision,
              'status', COALESCE(ac.status::text, 'UNKNOWN'),
              'originalStatus', ac.original_status,
              'freshnessStatus', COALESCE(ac.freshness_status::text, 'UNVERIFIED')
            ))
            FROM evses e
            LEFT JOIN connectors c ON c.evse_id = e.id AND c.deleted_at IS NULL
            LEFT JOIN connector_standards std ON std.id = c.connector_standard_id
            LEFT JOIN availability_current ac ON ac.evse_id = e.id
            WHERE e.station_id = cs.id AND e.deleted_at IS NULL
          ),
          '[]'::json
        ) AS connectors
      FROM charging_stations cs
      CROSS JOIN origin
      LEFT JOIN operators o ON o.id = cs.operator_id
      WHERE cs.deleted_at IS NULL
        AND cs.is_active = true
        AND ST_DWithin(cs.location, origin.pt, $3::double precision)
        AND ($4::text IS NULL OR cs.service_type::text = $4::text)
        AND ($5::text IS NULL OR cs.freshness_status::text = $5::text)
        AND ($6::text IS NULL OR o.provider_key = $6::text)
        AND (
          ($7::text IS NULL AND $8::text IS NULL AND $9::numeric IS NULL AND $10::text IS NULL)
          OR EXISTS (
            SELECT 1 FROM evses e2
            LEFT JOIN connectors c2 ON c2.evse_id = e2.id AND c2.deleted_at IS NULL
            LEFT JOIN connector_standards std2 ON std2.id = c2.connector_standard_id
            LEFT JOIN availability_current ac2 ON ac2.evse_id = e2.id
            WHERE e2.station_id = cs.id AND e2.deleted_at IS NULL
              AND ($7::text IS NULL OR std2.code::text = $7::text)
              AND ($8::text IS NULL OR c2.mode::text = $8::text)
              AND ($9::numeric IS NULL OR c2.max_power_kw >= $9::numeric)
              AND ($10::text IS NULL OR COALESCE(ac2.status::text, 'UNKNOWN') = $10::text)
          )
        )
      ORDER BY distance_meters ASC
      LIMIT $11::int OFFSET $12::int
    `;

    const res = await this.pool.query(sql, params);
    return { items: res.rows, meta: { page, limit, radiusKm: radiusMeters / 1000 } };
  }

  async search(query: Record<string, unknown>) {
    const q = typeof query.q === 'string' ? query.q.trim() : '';
    const city = typeof query.city === 'string' ? query.city.trim() : null;
    const { page, limit, offset } = parsePagination(query.page, query.limit, 20, 50);

    const res = await this.pool.query(
      `SELECT cs.id, cs.name, cs.address, cs.city, cs.state, cs.latitude, cs.longitude,
              cs.service_type, cs.access_type, cs.source_type, cs.source_name, cs.verified_at,
              cs.freshness_status, cs.qualitative_reliability,
              o.provider_key AS operator_key, o.name AS operator_name, o.is_sandbox AS operator_is_sandbox
       FROM charging_stations cs
       LEFT JOIN operators o ON o.id = cs.operator_id
       WHERE cs.deleted_at IS NULL AND cs.is_active = true
         AND ($1::text = '' OR cs.name ILIKE '%' || $1 || '%' OR cs.address ILIKE '%' || $1 || '%' OR cs.city ILIKE '%' || $1 || '%')
         AND ($2::text IS NULL OR lower(cs.city) = lower($2))
       ORDER BY cs.verified_at DESC NULLS LAST, cs.name ASC
       LIMIT $3::int OFFSET $4::int`,
      [q, city || null, limit, offset],
    );
    return { items: res.rows, meta: { page, limit, query: q } };
  }

  async getById(id: string) {
    const res = await this.pool.query(
      `SELECT cs.*, o.provider_key AS operator_key, o.name AS operator_name, o.is_sandbox AS operator_is_sandbox
       FROM charging_stations cs
       LEFT JOIN operators o ON o.id = cs.operator_id
       WHERE cs.id = $1 AND cs.deleted_at IS NULL`,
      [id],
    );
    if (!res.rows[0]) throw new NotFoundException({ code: 'STATION_NOT_FOUND', message: 'Station not found.' });
    const [hours, restrictions] = await Promise.all([
      this.pool.query(`SELECT day_of_week, is_24x7, is_closed, open_time, close_time FROM station_operating_hours WHERE station_id = $1 ORDER BY day_of_week`, [id]),
      this.pool.query(`SELECT restriction_type, description, requires_rfid, requires_membership FROM charging_access_restrictions WHERE station_id = $1`, [id]),
    ]);
    return { ...res.rows[0], operatingHours: hours.rows, accessRestrictions: restrictions.rows };
  }

  async getConnectors(stationId: string) {
    const res = await this.pool.query(
      `SELECT e.id AS evse_id, e.evse_uid, e.service_type,
              c.id AS connector_id, std.code, std.display_name, std.standard_ref,
              c.mode, c.max_power_kw::double precision AS max_power_kw,
              c.voltage_min_v, c.voltage_max_v, c.amperage_max_a, c.protocol,
              c.requires_adapter, c.requires_portable_charger,
              c.source_type, c.source_name, c.verified_at, c.freshness_status
       FROM evses e
       LEFT JOIN connectors c ON c.evse_id = e.id AND c.deleted_at IS NULL
       LEFT JOIN connector_standards std ON std.id = c.connector_standard_id
       WHERE e.station_id = $1 AND e.deleted_at IS NULL
       ORDER BY e.id, c.max_power_kw DESC NULLS LAST`,
      [stationId],
    );
    return res.rows;
  }

  async getAvailability(stationId: string) {
    const res = await this.pool.query(
      `SELECT e.id AS evse_id, e.evse_uid,
              COALESCE(ac.status::text, 'UNKNOWN') AS status,
              ac.original_status, ac.source_type, ac.source_name,
              ac.provider_updated_at, ac.received_at, ac.synced_at,
              COALESCE(ac.freshness_status::text, 'UNVERIFIED') AS freshness_status
       FROM evses e
       LEFT JOIN availability_current ac ON ac.evse_id = e.id
       WHERE e.station_id = $1 AND e.deleted_at IS NULL`,
      [stationId],
    );
    return res.rows;
  }

  async getTariffs(stationId: string) {
    const res = await this.pool.query(
      `SELECT t.id, t.connector_id, t.currency, t.tax_included, t.valid_from, t.valid_until,
              t.source_type, t.source_name, t.verified_at, t.freshness_status,
              COALESCE(
                (SELECT json_agg(json_build_object(
                  'type', tc.component_type,
                  'price', tc.price::double precision,
                  'stepSize', tc.step_size::double precision,
                  'gstRatePct', tc.gst_rate_pct::double precision
                )) FROM tariff_components tc WHERE tc.tariff_id = t.id),
                '[]'::json
              ) AS components
       FROM tariffs t
       WHERE t.station_id = $1
         AND (t.valid_until IS NULL OR t.valid_until >= now())
       ORDER BY t.verified_at DESC NULLS LAST`,
      [stationId],
    );
    return res.rows;
  }
}
