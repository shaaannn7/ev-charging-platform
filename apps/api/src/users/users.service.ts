import { Inject, Injectable, NotFoundException } from '@nestjs/common';
import type { Pool } from 'pg';
import { PG_POOL } from '../infra.module.js';

@Injectable()
export class UsersService {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}

  async getMe(userId: string) {
    const res = await this.pool.query(
      `SELECT u.id, u.phone_e164, u.full_name, u.email, u.language_code, u.created_at,
              p.preferred_language, p.distance_unit, p.notify_report_updates, p.notify_station_alerts,
              ARRAY_REMOVE(ARRAY_AGG(r.name), NULL) AS roles
       FROM users u
       LEFT JOIN user_preferences p ON p.user_id = u.id
       LEFT JOIN user_roles ur ON ur.user_id = u.id
       LEFT JOIN roles r ON r.id = ur.role_id
       WHERE u.id = $1
       GROUP BY u.id, p.user_id`,
      [userId],
    );
    if (!res.rows[0]) throw new NotFoundException({ code: 'USER_NOT_FOUND', message: 'User not found.' });
    return res.rows[0];
  }

  async updateMe(userId: string, patch: { fullName?: string | undefined; email?: string | undefined; languageCode?: string | undefined }) {
    const res = await this.pool.query(
      `UPDATE users
       SET full_name = COALESCE($2, full_name),
           email = COALESCE($3, email),
           language_code = COALESCE($4, language_code),
           updated_at = now()
       WHERE id = $1
       RETURNING id, phone_e164, full_name, email, language_code, updated_at`,
      [userId, patch.fullName ?? null, patch.email ?? null, patch.languageCode ?? null],
    );
    if (patch.languageCode) {
      await this.pool.query(
        `UPDATE user_preferences SET preferred_language = $2, updated_at = now() WHERE user_id = $1`,
        [userId, patch.languageCode],
      );
    }
    return res.rows[0];
  }

  async listSessions(userId: string) {
    const res = await this.pool.query(
      `SELECT s.id, s.device_id, d.device_label, d.platform, d.app_version,
              s.expires_at, s.revoked_at, s.created_at
       FROM user_sessions s
       LEFT JOIN user_devices d ON d.id = s.device_id
       WHERE s.user_id = $1
       ORDER BY s.created_at DESC
       LIMIT 50`,
      [userId],
    );
    return res.rows;
  }

  async exportMyData(userId: string) {
    const [profile, vehicles, saved, reports, tickets] = await Promise.all([
      this.getMe(userId),
      this.listUserVehicles(userId),
      this.pool.query(`SELECT station_id, created_at FROM saved_stations WHERE user_id = $1`, [userId]),
      this.pool.query(`SELECT id, station_id, category, description, status, created_at FROM user_reports WHERE user_id = $1`, [userId]),
      this.pool.query(`SELECT id, subject, status, created_at FROM support_tickets WHERE user_id = $1`, [userId]),
    ]);
    return {
      exportedAt: new Date().toISOString(),
      profile,
      garage: vehicles,
      savedStations: saved.rows,
      reports: reports.rows,
      supportTickets: tickets.rows,
    };
  }

  async listUserVehicles(userId: string) {
    const res = await this.pool.query(
      `SELECT uv.id, uv.vehicle_id, uv.nickname, uv.is_primary, uv.created_at,
              v.category, v.service_type, v.spec_status, v.ac_supported, v.dc_supported,
              v.max_ac_kw, v.max_dc_kw, m.name AS manufacturer_name, mo.name AS model_name,
              vv.name AS variant_name, vv.model_year
       FROM user_vehicles uv
       JOIN vehicles v ON v.id = uv.vehicle_id
       JOIN vehicle_variants vv ON vv.id = v.variant_id
       JOIN vehicle_models mo ON mo.id = vv.model_id
       JOIN manufacturers m ON m.id = mo.manufacturer_id
       WHERE uv.user_id = $1 AND uv.deleted_at IS NULL
       ORDER BY uv.is_primary DESC, uv.created_at ASC`,
      [userId],
    );
    return res.rows;
  }

  async addUserVehicle(userId: string, body: { vehicleId: string; nickname?: string | undefined; isPrimary?: boolean | undefined }) {
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      const vCheck = await client.query(`SELECT id FROM vehicles WHERE id = $1 AND deleted_at IS NULL`, [body.vehicleId]);
      if (!vCheck.rowCount) {
        throw new NotFoundException({ code: 'VEHICLE_NOT_FOUND', message: 'Catalog vehicle not found.' });
      }
      const existingCount = await client.query<{ cnt: string }>(
        `SELECT COUNT(*)::text AS cnt FROM user_vehicles WHERE user_id = $1 AND deleted_at IS NULL`,
        [userId],
      );
      const makePrimary = body.isPrimary === true || Number(existingCount.rows[0]?.cnt ?? 0) === 0;
      if (makePrimary) {
        await client.query(`UPDATE user_vehicles SET is_primary = false WHERE user_id = $1 AND is_primary = true`, [userId]);
      }
      const res = await client.query(
        `INSERT INTO user_vehicles (user_id, vehicle_id, nickname, is_primary)
         VALUES ($1, $2, $3, $4)
         RETURNING id, vehicle_id, nickname, is_primary, created_at`,
        [userId, body.vehicleId, body.nickname ?? null, makePrimary],
      );
      await client.query('COMMIT');
      return res.rows[0];
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  }

  async updateUserVehicle(
    userId: string,
    id: string,
    body: { nickname?: string | undefined; isPrimary?: boolean | undefined },
  ) {
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      const own = await client.query(
        `SELECT id FROM user_vehicles WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL`,
        [id, userId],
      );
      if (!own.rowCount) throw new NotFoundException({ code: 'GARAGE_ITEM_NOT_FOUND', message: 'Garage vehicle not found.' });
      if (body.isPrimary === true) {
        await client.query(`UPDATE user_vehicles SET is_primary = false WHERE user_id = $1 AND is_primary = true`, [userId]);
      }
      const res = await client.query(
        `UPDATE user_vehicles
         SET nickname = COALESCE($3, nickname),
             is_primary = COALESCE($4, is_primary),
             updated_at = now()
         WHERE id = $1 AND user_id = $2
         RETURNING id, vehicle_id, nickname, is_primary, updated_at`,
        [id, userId, body.nickname ?? null, body.isPrimary ?? null],
      );
      await client.query('COMMIT');
      return res.rows[0];
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  }

  async deleteUserVehicle(userId: string, id: string) {
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      const del = await client.query<{ is_primary: boolean }>(
        `UPDATE user_vehicles SET deleted_at = now(), is_primary = false
         WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL
         RETURNING is_primary`,
        [id, userId],
      );
      if (!del.rowCount) throw new NotFoundException({ code: 'GARAGE_ITEM_NOT_FOUND', message: 'Garage vehicle not found.' });
      if (del.rows[0]?.is_primary) {
        await client.query(
          `UPDATE user_vehicles SET is_primary = true
           WHERE id = (
             SELECT id FROM user_vehicles WHERE user_id = $1 AND deleted_at IS NULL
             ORDER BY created_at ASC LIMIT 1
           )`,
          [userId],
        );
      }
      await client.query('COMMIT');
      return { deleted: true };
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  }
}
