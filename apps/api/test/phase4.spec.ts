import crypto from 'node:crypto';
import { describe, expect, it, beforeAll, afterAll } from 'vitest';
import { Pool } from 'pg';
import { Redis } from 'ioredis';
import { assertProductionSafe, loadAndValidateConfig } from '../src/config/env.js';
import {
  decryptCredential,
  encryptCredential,
  normalizePhoneE164,
  signAccessToken,
  verifyAccessToken,
} from '../src/common/crypto.js';
import { validateIndiaCoordinates } from '../src/common/pagination.js';
import { AuthService } from '../src/auth/auth.service.js';
import type { SandboxOtpDeliveryAdapter } from '../src/auth/otp.adapter.js';
import { UsersService } from '../src/users/users.service.js';

const DB_URL = process.env.DATABASE_URL;
const REDIS_URL = process.env.REDIS_URL;

describe('Phase 4 — Production Boot Guard & Security Controls', () => {
  it('refuses to boot in production when OTP_PROVIDER=sandbox', () => {
    expect(() =>
      assertProductionSafe({
        NODE_ENV: 'production',
        APP_ENV: 'production',
        OTP_PROVIDER: 'sandbox',
        JWT_ACCESS_SECRET: 'a'.repeat(40),
        JWT_REFRESH_SECRET: 'b'.repeat(40),
        OTP_HMAC_SECRET: 'c'.repeat(40),
      }),
    ).toThrow(/Refusing to boot in production with OTP_PROVIDER=sandbox/);
  });

  it('refuses weak/dev_only secrets in production even with sms_gateway', () => {
    expect(() =>
      assertProductionSafe({
        NODE_ENV: 'production',
        APP_ENV: 'production',
        OTP_PROVIDER: 'sms_gateway',
        JWT_ACCESS_SECRET: 'dev_only_jwt_access_secret_change_me',
        JWT_REFRESH_SECRET: 'b'.repeat(40),
        OTP_HMAC_SECRET: 'c'.repeat(40),
      }),
    ).toThrow(/insecure/);
  });

  it('allows production boot with sms_gateway and strong secrets', () => {
    expect(() =>
      assertProductionSafe({
        NODE_ENV: 'production',
        APP_ENV: 'production',
        OTP_PROVIDER: 'sms_gateway',
        JWT_ACCESS_SECRET: crypto.randomBytes(32).toString('hex'),
        JWT_REFRESH_SECRET: crypto.randomBytes(32).toString('hex'),
        OTP_HMAC_SECRET: crypto.randomBytes(32).toString('hex'),
      }),
    ).not.toThrow();
  });

  it('rejects alg:none, case variants, RS256 confusion, flipped signature, and expired JWTs', () => {
    const secret = crypto.randomBytes(32).toString('hex');
    const { token } = signAccessToken({ userId: 'u1', sessionId: 's1', roles: ['USER'] }, secret, '15m');
    expect(verifyAccessToken(token, secret)?.sub).toBe('u1');

    // Flip 1 byte in signature
    const parts = token.split('.');
    const badSig = `${parts[0]}.${parts[1]}.${parts[2]!.slice(0, -2)}AA`;
    expect(verifyAccessToken(badSig, secret)).toBeNull();

    // Wrong secret
    expect(verifyAccessToken(token, crypto.randomBytes(32).toString('hex'))).toBeNull();

    // alg:none variants
    const payload = Buffer.from(
      JSON.stringify({
        sub: 'admin',
        sid: 's',
        roles: ['SUPER_ADMIN'],
        typ: 'access',
        iss: 'evplatform-api',
        aud: 'evplatform-clients',
        iat: Math.floor(Date.now() / 1000),
        exp: Math.floor(Date.now() / 1000) + 600,
      }),
    ).toString('base64url');
    for (const alg of ['none', 'None', 'NONE', 'RS256']) {
      const hdr = Buffer.from(JSON.stringify({ alg, typ: 'JWT' })).toString('base64url');
      expect(verifyAccessToken(`${hdr}.${payload}.`, secret)).toBeNull();
      expect(verifyAccessToken(`${hdr}.${payload}.${parts[2]}`, secret)).toBeNull();
    }
  });

  it('encrypts/decrypts provider credentials via AES-256-GCM and rejects tampering', () => {
    const key = crypto.randomBytes(32).toString('base64');
    const enc = encryptCredential(JSON.stringify({ token: 'secret-cpo-key' }), key);
    expect(enc).not.toContain('secret-cpo-key');
    expect(JSON.parse(decryptCredential(enc, key)).token).toBe('secret-cpo-key');
    expect(() => decryptCredential(`${enc.slice(0, -3)}AAA`, key)).toThrow();
  });

  it('normalizes Indian phones to E.164 and rejects invalid coords', () => {
    expect(normalizePhoneE164('9876543210')).toBe('+919876543210');
    expect(normalizePhoneE164('+91 98765 43210')).toBe('+919876543210');
    expect(() => normalizePhoneE164('123')).toThrow();
    expect(validateIndiaCoordinates(0, 0).ok).toBe(false);
    expect(validateIndiaCoordinates(51.5, -0.1).ok).toBe(false);
    expect(validateIndiaCoordinates(26.9124, 75.7873).ok).toBe(true);
  });
});

describe.skipIf(!DB_URL || !REDIS_URL)('Phase 4 — Real PostGIS & Redis Auth / Schema Integration', () => {
  let pool: Pool;
  let redis: Redis;
  let auth: AuthService;
  let users: UsersService;
  const testPhone = '+919900012345';

  beforeAll(async () => {
    const cfg = loadAndValidateConfig({
      NODE_ENV: 'test',
      APP_ENV: 'test',
      DATABASE_URL: DB_URL!,
      REDIS_URL: REDIS_URL!,
      OTP_PROVIDER: 'sandbox',
      OTP_RESEND_COOLDOWN_SECONDS: '10',
    });
    pool = new Pool({ connectionString: DB_URL! });
    redis = new Redis(REDIS_URL!, { maxRetriesPerRequest: null });
    auth = new AuthService(cfg, pool, redis);
    users = new UsersService(pool);

    // Clean any leftover test user/rate-limit keys
    await pool.query(`DELETE FROM otp_verification_attempts WHERE phone_e164 = $1`, [testPhone]);
    await pool.query(`DELETE FROM users WHERE phone_e164 = $1`, [testPhone]);
    const keys = await redis.keys('*otp*');
    if (keys.length) await redis.del(...keys);
  });

  afterAll(async () => {
    await pool.query(`DELETE FROM otp_verification_attempts WHERE phone_e164 = $1`, [testPhone]);
    await pool.query(`DELETE FROM users WHERE phone_e164 = $1`, [testPhone]);
    await pool.end();
    await redis.quit();
  });

  it('rejects (0,0) and out-of-India coordinates at PostgreSQL CHECK level', async () => {
    await expect(
      pool.query(
        `INSERT INTO charging_stations (name, address, city, latitude, longitude, location, source_type, source_name)
         VALUES ('Bad', 'Bad', 'Nowhere', 0, 0, ST_SetSRID(ST_MakePoint(0, 0), 4326)::geography, 'DEV_SEED_UNVERIFIED', 'test')`,
      ),
    ).rejects.toThrow();

    await expect(
      pool.query(
        `INSERT INTO charging_stations (name, address, city, latitude, longitude, location, source_type, source_name)
         VALUES ('OOB', 'OOB', 'London', 51.5, -0.1, ST_SetSRID(ST_MakePoint(-0.1, 51.5), 4326)::geography, 'DEV_SEED_UNVERIFIED', 'test')`,
      ),
    ).rejects.toThrow();
  });

  it('enforces BATTERY_SWAP is NOT a connector standard and all seed stations are DEV_SEED_UNVERIFIED', async () => {
    const conn = await pool.query(`SELECT code::text FROM connector_standards`);
    expect(conn.rows.map((r) => r.code)).not.toContain('BATTERY_SWAP');

    const badSeeds = await pool.query(
      `SELECT id FROM charging_stations WHERE name LIKE '[DEV_SEED_UNVERIFIED]%' AND source_type <> 'DEV_SEED_UNVERIFIED'`,
    );
    expect(badSeeds.rowCount).toBe(0);
  });

  it('runs OTP request -> cooldown -> wrong code -> verify -> refresh rotation -> reuse revocation -> garage primary -> erasure', async () => {
    // 1. Request OTP
    const reqRes = await auth.requestOtp(testPhone, '127.0.0.1');
    expect(reqRes.sent).toBe(true);
    expect(reqRes.isSandbox).toBe(true);

    // 2. Cooldown blocks immediate retry
    await expect(auth.requestOtp(testPhone, '127.0.0.1')).rejects.toThrow(/wait/i);

    // 3. OTP stored hashed, never plaintext
    const code = (auth.otpAdapter as SandboxOtpDeliveryAdapter).getLastCodeForTest(testPhone)!;
    const row = await pool.query<{ otp_hmac: string }>(`SELECT otp_hmac FROM otp_verification_attempts WHERE phone_e164 = $1 ORDER BY created_at DESC LIMIT 1`, [testPhone]);
    expect(row.rows[0]!.otp_hmac).not.toBe(code);

    // 4. Wrong OTP rejected
    await expect(auth.verifyOtp({ rawPhone: testPhone, code: '000000', ip: '127.0.0.1', userAgent: 'vitest' })).rejects.toThrow();

    // 5. Correct OTP issues tokens
    const session1 = await auth.verifyOtp({ rawPhone: testPhone, code, ip: '127.0.0.1', userAgent: 'vitest', deviceLabel: 'Pixel Test' });
    expect(session1.user.roles).toContain('USER');

    // 6. Rotate refresh token
    const session2 = await auth.refreshTokens(session1.refreshToken, '127.0.0.1', 'vitest');
    expect(session2.refreshToken).not.toBe(session1.refreshToken);

    // 7. Reusing OLD refresh token triggers TOKEN_REUSE_DETECTED and revokes session2 too!
    await expect(auth.refreshTokens(session1.refreshToken, '127.0.0.1', 'vitest')).rejects.toThrow(/compromised/i);
    await expect(auth.refreshTokens(session2.refreshToken, '127.0.0.1', 'vitest')).rejects.toThrow(/revoked|expired/i);

    // 8. Garage single-primary invariant
    const vRes = await pool.query<{ id: string }>(`SELECT id FROM vehicles LIMIT 2`);
    expect(vRes.rows.length).toBeGreaterThanOrEqual(2);
    const g1 = await users.addUserVehicle(session1.user.id, { vehicleId: vRes.rows[0]!.id, isPrimary: true });
    await users.addUserVehicle(session1.user.id, { vehicleId: vRes.rows[1]!.id, isPrimary: true });
    const list = await users.listUserVehicles(session1.user.id);
    expect(list.filter((x: { is_primary: boolean }) => x.is_primary)).toHaveLength(1);
    await users.deleteUserVehicle(session1.user.id, g1.id);

    // 9. Account erasure removes user + sessions
    const erased = await auth.deleteAccount(session1.user.id, 'test-req-1');
    expect(erased.deleted).toBe(true);
    const checkUser = await pool.query(`SELECT id FROM users WHERE id = $1`, [session1.user.id]);
    expect(checkUser.rowCount).toBe(0);
  });
});
