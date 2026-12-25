import 'reflect-metadata';
import crypto from 'node:crypto';
import { describe, expect, it, beforeAll, afterAll } from 'vitest';
import { NestFactory } from '@nestjs/core';
import type { INestApplication } from '@nestjs/common';
import { Pool } from 'pg';
import { Redis } from 'ioredis';
import { AppModule } from '../src/app.module.js';
import { ApiExceptionFilter } from '../src/common/http-exception.filter.js';
import { signAccessToken } from '../src/common/crypto.js';
import type { AuthRequest } from '../src/common/guards.js';
import type { NextFunction, Response } from 'express';

const DB_URL = process.env.DATABASE_URL;
const REDIS_URL = process.env.REDIS_URL;

describe.skipIf(!DB_URL || !REDIS_URL)('Phase 10 — RBAC 403 Gate on All Admin Routes & Journey 3 E2E', () => {
  let app: INestApplication;
  let baseUrl: string;
  let pool: Pool;
  let redis: Redis;
  let userId: string;
  let adminId: string;
  let userToken: string;
  let adminToken: string;
  let stationId: string;
  let createdReportId: string;
  const userPhone = '+919900099001';
  const adminPhone = '+919900099002';

  beforeAll(async () => {
    process.env.NODE_ENV = 'test';
    process.env.APP_ENV = 'test';
    process.env.OTP_PROVIDER = 'sandbox';
    process.env.JWT_ACCESS_SECRET = crypto.randomBytes(32).toString('hex');

    pool = new Pool({ connectionString: DB_URL! });
    redis = new Redis(REDIS_URL!, { maxRetriesPerRequest: null });

    await pool.query(`DELETE FROM users WHERE phone_e164 IN ($1, $2)`, [userPhone, adminPhone]);
    const uRes = await pool.query<{ id: string }>(`INSERT INTO users (phone_e164) VALUES ($1) RETURNING id`, [userPhone]);
    userId = uRes.rows[0]!.id;
    const aRes = await pool.query<{ id: string }>(`INSERT INTO users (phone_e164) VALUES ($1) RETURNING id`, [adminPhone]);
    adminId = aRes.rows[0]!.id;

    await pool.query(`INSERT INTO user_roles (user_id, role_id) SELECT $1, id FROM roles WHERE name = 'USER'`, [userId]);
    await pool.query(`INSERT INTO user_roles (user_id, role_id) SELECT $1, id FROM roles WHERE name = 'ADMIN'`, [adminId]);

    const sRes = await pool.query<{ id: string }>(`SELECT id FROM charging_stations LIMIT 1`);
    stationId = sRes.rows[0]!.id;

    userToken = signAccessToken({ userId, sessionId: 's-u', roles: ['USER'] }, process.env.JWT_ACCESS_SECRET!, '15m').token;
    adminToken = signAccessToken({ userId: adminId, sessionId: 's-a', roles: ['ADMIN'] }, process.env.JWT_ACCESS_SECRET!, '15m').token;

    app = await NestFactory.create(AppModule, { logger: false });
    app.setGlobalPrefix('api/v1');
    app.use((req: AuthRequest, res: Response, next: NextFunction) => {
      req.requestId = crypto.randomUUID();
      res.setHeader('X-Request-Id', req.requestId);
      next();
    });
    app.useGlobalFilters(new ApiExceptionFilter());
    await app.listen(0, '127.0.0.1');
    const addr = app.getHttpServer().address() as { port: number };
    baseUrl = `http://127.0.0.1:${addr.port}/api/v1`;
  });

  afterAll(async () => {
    if (createdReportId) {
      await pool.query(`DELETE FROM report_moderation WHERE report_id = $1`, [createdReportId]);
      await pool.query(`DELETE FROM user_reports WHERE id = $1`, [createdReportId]);
    }
    await pool.query(`DELETE FROM audit_logs WHERE actor_user_id IN ($1, $2)`, [userId, adminId]);
    await pool.query(`DELETE FROM users WHERE id IN ($1, $2)`, [userId, adminId]);
    await app?.close();
    await pool.end();
    await redis.quit();
  });

  it('returns 401 unauthenticated and 403 for non-admin USER on EVERY admin route', async () => {
    const adminRoutes: Array<[string, string]> = [
      ['GET', '/admin/dashboard'],
      ['GET', '/admin/stations'],
      ['GET', '/admin/stations/merge'],
      ['POST', '/admin/stations/merge'],
      ['GET', '/admin/vehicles'],
      ['GET', '/admin/operators'],
      ['GET', '/admin/reports'],
      ['PATCH', `/admin/reports/${crypto.randomUUID()}`],
      ['GET', '/admin/integrations'],
      ['GET', '/admin/sync-logs'],
      ['GET', '/admin/pilot-regions'],
      ['GET', '/admin/audit-logs'],
    ];

    for (const [method, path] of adminRoutes) {
      const noAuth = await fetch(`${baseUrl}${path}`, { method });
      expect(noAuth.status, `expected 401 on ${method} ${path}`).toBe(401);

      const asUser = await fetch(`${baseUrl}${path}`, {
        method,
        headers: { Authorization: `Bearer ${userToken}`, 'Content-Type': 'application/json' },
        ...(method !== 'GET' ? { body: JSON.stringify({}) } : {}),
      });
      expect(asUser.status, `expected 403 on ${method} ${path}`).toBe(403);
    }
  });

  it('executes E2E Journey 3: user report -> EXIF-stripped evidence -> admin approve -> station updated -> audit log', async () => {
    // 1. User submits report
    const createRes = await fetch(`${baseUrl}/chargers/${stationId}/reports`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${userToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ category: 'NOT_WORKING', description: 'Connector latch stuck' }),
    });
    expect(createRes.status).toBe(201);
    const created = (await createRes.json()) as { data: { id: string; status: string } };
    createdReportId = created.data.id;
    expect(created.data.status).toBe('PENDING');

    // 2. Upload JPEG with EXIF GPS payload
    const exif = Buffer.from('Exif\0\0GPS_26_75', 'ascii');
    const app1 = Buffer.alloc(4 + exif.length);
    app1[0] = 0xff;
    app1[1] = 0xe1;
    app1.writeUInt16BE(exif.length + 2, 2);
    exif.copy(app1, 4);
    const jpg = Buffer.concat([
      Buffer.from([0xff, 0xd8]),
      app1,
      Buffer.from([0xff, 0xda, 0x00, 0x08, 0x01, 0x01, 0x00, 0x00, 0x3f, 0x00, 0xaa, 0xff, 0xd9]),
    ]);

    const evRes = await fetch(`${baseUrl}/chargers/${stationId}/reports/${createdReportId}/evidence`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${userToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ base64Data: jpg.toString('base64') }),
    });
    expect(evRes.status).toBe(201);
    const evJson = (await evRes.json()) as { data: { exif_stripped: boolean; bytesRemoved: number } };
    expect(evJson.data.exif_stripped).toBe(true);
    expect(evJson.data.bytesRemoved).toBeGreaterThan(0);

    // 3. Admin approves report
    const modRes = await fetch(`${baseUrl}/admin/reports/${createdReportId}`, {
      method: 'PATCH',
      headers: { Authorization: `Bearer ${adminToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ decision: 'APPROVED', notes: 'Verified fixture test' }),
    });
    expect(modRes.status).toBe(200);

    // 4. Station freshness updated & audit log written
    const stRes = await fetch(`${baseUrl}/chargers/${stationId}`);
    const stJson = (await stRes.json()) as { data: { freshness_status: string } };
    expect(stJson.data.freshness_status).toBe('USER_REPORTED');

    const auditRes = await fetch(`${baseUrl}/admin/audit-logs`, {
      headers: { Authorization: `Bearer ${adminToken}` },
    });
    expect(auditRes.status).toBe(200);
    const auditJson = (await auditRes.json()) as { data: Array<{ action: string; entity_id: string }> };
    expect(auditJson.data.some((a) => a.action === 'REPORT_MODERATED' && a.entity_id === createdReportId)).toBe(true);

    // 5. Admin operators route never exposes secrets
    const opRes = await fetch(`${baseUrl}/admin/operators`, {
      headers: { Authorization: `Bearer ${adminToken}` },
    });
    const opText = await opRes.text();
    expect(opText).not.toContain('encrypted_payload');

    // Reset station fixture freshness back to UNVERIFIED after test
    await pool.query(`UPDATE charging_stations SET freshness_status = 'UNVERIFIED', qualitative_reliability = 'UNVERIFIED_NEW' WHERE id = $1`, [stationId]);
  });
});
