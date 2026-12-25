import crypto from 'node:crypto';
import {
  BadRequestException,
  HttpException,
  HttpStatus,
  Inject,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import type { Pool } from 'pg';
import type { Redis } from 'ioredis';
import type { OtpDeliveryAdapter } from '@evplatform/shared-types';
import { APP_CONFIG, PG_POOL, REDIS_CLIENT } from '../infra.module.js';
import type { AppConfig } from '../config/env.js';
import {
  generateRefreshToken,
  hashOtpHmac,
  normalizePhoneE164,
  sha256Hex,
  signAccessToken,
  timingSafeHexEqual,
} from '../common/crypto.js';
import { SandboxOtpDeliveryAdapter, UnconfiguredSmsGatewayAdapter } from './otp.adapter.js';

@Injectable()
export class AuthService {
  readonly otpAdapter: OtpDeliveryAdapter;

  constructor(
    @Inject(APP_CONFIG) private readonly cfg: AppConfig,
    @Inject(PG_POOL) private readonly pool: Pool,
    @Inject(REDIS_CLIENT) private readonly redis: Redis,
  ) {
    this.otpAdapter =
      cfg.OTP_PROVIDER === 'sandbox'
        ? new SandboxOtpDeliveryAdapter()
        : new UnconfiguredSmsGatewayAdapter();
  }

  private async checkRateLimit(key: string, limit: number, windowSeconds: number): Promise<void> {
    const count = await this.redis.incr(key);
    if (count === 1) await this.redis.expire(key, windowSeconds);
    if (count > limit) {
      throw new HttpException(
        { code: 'RATE_LIMITED', message: 'Too many OTP requests. Please try again later.' },
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
  }

  async requestOtp(rawPhone: string, ip: string): Promise<{
    sent: boolean;
    ttlSeconds: number;
    cooldownSeconds: number;
    isSandbox: boolean;
  }> {
    let phone: string;
    try {
      phone = normalizePhoneE164(rawPhone);
    } catch {
      throw new BadRequestException({ code: 'INVALID_PHONE', message: 'Valid E.164 or +91 phone number required.' });
    }

    // Per-IP and per-phone rate limits + resend cooldown
    await this.checkRateLimit(`rl:otp:ip:${ip}`, 20, 3600);
    await this.checkRateLimit(`rl:otp:phone:${sha256Hex(phone)}`, 5, 3600);

    const cooldownKey = `cd:otp:${sha256Hex(phone)}`;
    const cooling = await this.redis.get(cooldownKey);
    if (cooling) {
      throw new HttpException(
        { code: 'OTP_COOLDOWN', message: `Please wait before requesting another OTP.` },
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    // Cryptographically random 6-digit OTP; NEVER stored plaintext in DB or logged
    const code = String(crypto.randomInt(100000, 1000000));
    const salt = crypto.randomBytes(16).toString('hex');
    const otpHmac = hashOtpHmac(code, salt, this.cfg.OTP_HMAC_SECRET);
    const expiresAt = new Date(Date.now() + this.cfg.OTP_TTL_SECONDS * 1000);

    await this.pool.query(
      `INSERT INTO otp_verification_attempts (phone_e164, otp_hmac, salt, provider, max_attempts, request_ip, expires_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7)`,
      [phone, otpHmac, salt, this.otpAdapter.providerName, this.cfg.OTP_MAX_ATTEMPTS, ip, expiresAt],
    );

    await this.otpAdapter.sendOtp(phone, code, this.cfg.OTP_TTL_SECONDS);
    await this.redis.set(cooldownKey, '1', 'EX', this.cfg.OTP_RESEND_COOLDOWN_SECONDS);

    return {
      sent: true,
      ttlSeconds: this.cfg.OTP_TTL_SECONDS,
      cooldownSeconds: this.cfg.OTP_RESEND_COOLDOWN_SECONDS,
      isSandbox: this.otpAdapter.isSandbox,
    };
  }

  async verifyOtp(params: {
    rawPhone: string;
    code: string;
    deviceLabel?: string | undefined;
    platform?: string | undefined;
    appVersion?: string | undefined;
    ip: string;
    userAgent: string;
  }): Promise<{
    accessToken: string;
    expiresInSeconds: number;
    refreshToken: string;
    user: { id: string; phoneE164: string; fullName: string | null; roles: string[] };
  }> {
    let phone: string;
    try {
      phone = normalizePhoneE164(params.rawPhone);
    } catch {
      throw new BadRequestException({ code: 'INVALID_PHONE', message: 'Valid phone number required.' });
    }
    if (!/^\d{6}$/.test(params.code)) {
      throw new BadRequestException({ code: 'INVALID_OTP_FORMAT', message: 'OTP must be 6 digits.' });
    }

    const attemptRes = await this.pool.query<{
      id: string;
      otp_hmac: string;
      salt: string;
      attempts_used: number;
      max_attempts: number;
      expires_at: Date;
      consumed_at: Date | null;
    }>(
      `SELECT id, otp_hmac, salt, attempts_used, max_attempts, expires_at, consumed_at
       FROM otp_verification_attempts
       WHERE phone_e164 = $1
       ORDER BY created_at DESC
       LIMIT 1`,
      [phone],
    );

    const attempt = attemptRes.rows[0];
    if (!attempt || attempt.consumed_at) {
      throw new UnauthorizedException({ code: 'OTP_INVALID', message: 'No active OTP request found.' });
    }
    if (attempt.expires_at.getTime() < Date.now()) {
      throw new UnauthorizedException({ code: 'OTP_EXPIRED', message: 'OTP has expired.' });
    }
    if (attempt.attempts_used >= attempt.max_attempts) {
      throw new HttpException(
        { code: 'OTP_ATTEMPTS_EXCEEDED', message: 'Maximum OTP attempts exceeded.' },
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    const computed = hashOtpHmac(params.code, attempt.salt, this.cfg.OTP_HMAC_SECRET);
    if (!timingSafeHexEqual(computed, attempt.otp_hmac)) {
      await this.pool.query(
        `UPDATE otp_verification_attempts SET attempts_used = attempts_used + 1 WHERE id = $1`,
        [attempt.id],
      );
      throw new UnauthorizedException({ code: 'OTP_INVALID', message: 'Invalid OTP code.' });
    }

    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      await client.query(`UPDATE otp_verification_attempts SET consumed_at = now() WHERE id = $1`, [attempt.id]);

      const userRes = await client.query<{ id: string; phone_e164: string; full_name: string | null; is_suspended: boolean }>(
        `INSERT INTO users (phone_e164) VALUES ($1)
         ON CONFLICT (phone_e164) DO UPDATE SET updated_at = now()
         RETURNING id, phone_e164, full_name, is_suspended`,
        [phone],
      );
      const user = userRes.rows[0]!;
      if (user.is_suspended) {
        throw new UnauthorizedException({ code: 'ACCOUNT_SUSPENDED', message: 'Account is suspended.' });
      }

      // Ensure baseline USER role
      await client.query(
        `INSERT INTO user_roles (user_id, role_id)
         SELECT $1, id FROM roles WHERE name = 'USER'
         ON CONFLICT DO NOTHING`,
        [user.id],
      );
      await client.query(
        `INSERT INTO user_preferences (user_id) VALUES ($1) ON CONFLICT DO NOTHING`,
        [user.id],
      );

      const rolesRes = await client.query<{ name: string }>(
        `SELECT r.name FROM user_roles ur JOIN roles r ON r.id = ur.role_id WHERE ur.user_id = $1`,
        [user.id],
      );
      const roles = rolesRes.rows.map((r) => r.name);

      const devRes = await client.query<{ id: string }>(
        `INSERT INTO user_devices (user_id, device_label, platform, app_version)
         VALUES ($1, $2, $3, $4) RETURNING id`,
        [user.id, params.deviceLabel ?? null, params.platform ?? 'android', params.appVersion ?? null],
      );

      const refresh = generateRefreshToken();
      const familyId = crypto.randomUUID();
      const exp = new Date(Date.now() + this.cfg.JWT_REFRESH_TTL_DAYS * 86400 * 1000);
      const sessRes = await client.query<{ id: string }>(
        `INSERT INTO user_sessions (user_id, device_id, refresh_token_hash, token_family_id, ip_address, user_agent, expires_at)
         VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING id`,
        [user.id, devRes.rows[0]!.id, refresh.hash, familyId, params.ip, params.userAgent, exp],
      );

      await client.query('COMMIT');
      const access = signAccessToken(
        { userId: user.id, sessionId: sessRes.rows[0]!.id, roles },
        this.cfg.JWT_ACCESS_SECRET,
        this.cfg.JWT_ACCESS_TTL,
      );

      return {
        accessToken: access.token,
        expiresInSeconds: access.expiresInSeconds,
        refreshToken: refresh.raw,
        user: { id: user.id, phoneE164: user.phone_e164, fullName: user.full_name, roles },
      };
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  }

  /**
   * Rotating refresh token exchange with token-family reuse detection.
   * Reusing an already-rotated token revokes the entire token family immediately.
   */
  async refreshTokens(rawRefreshToken: string, ip: string, userAgent: string): Promise<{
    accessToken: string;
    expiresInSeconds: number;
    refreshToken: string;
  }> {
    if (!rawRefreshToken || rawRefreshToken.length < 20) {
      throw new UnauthorizedException({ code: 'INVALID_REFRESH', message: 'Invalid refresh token.' });
    }
    const hash = sha256Hex(rawRefreshToken);
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      const res = await client.query<{
        id: string;
        user_id: string;
        device_id: string | null;
        token_family_id: string;
        replaced_by_session_id: string | null;
        revoked_at: Date | null;
        expires_at: Date;
      }>(
        `SELECT id, user_id, device_id, token_family_id, replaced_by_session_id, revoked_at, expires_at
         FROM user_sessions WHERE refresh_token_hash = $1 FOR UPDATE`,
        [hash],
      );
      const sess = res.rows[0];
      if (!sess) {
        throw new UnauthorizedException({ code: 'INVALID_REFRESH', message: 'Invalid refresh token.' });
      }

      if (sess.replaced_by_session_id) {
        // Token reuse detected! Revoke entire family and record audit event
        await client.query(
          `UPDATE user_sessions SET revoked_at = COALESCE(revoked_at, now()), reuse_detected_at = now()
           WHERE token_family_id = $1`,
          [sess.token_family_id],
        );
        await client.query(
          `INSERT INTO audit_logs (actor_user_id, action, entity_type, entity_id, metadata_json)
           VALUES ($1, 'REFRESH_TOKEN_REUSE_DETECTED', 'user_session_family', $2, '{}'::jsonb)`,
          [sess.user_id, sess.token_family_id],
        );
        await client.query('COMMIT');
        throw new UnauthorizedException({
          code: 'TOKEN_REUSE_DETECTED',
          message: 'Session compromised and revoked. Please sign in again.',
        });
      }

      if (sess.revoked_at || sess.expires_at.getTime() < Date.now()) {
        throw new UnauthorizedException({ code: 'SESSION_EXPIRED', message: 'Session expired or revoked.' });
      }

      const newRefresh = generateRefreshToken();
      const exp = new Date(Date.now() + this.cfg.JWT_REFRESH_TTL_DAYS * 86400 * 1000);
      const nextRes = await client.query<{ id: string }>(
        `INSERT INTO user_sessions (user_id, device_id, refresh_token_hash, token_family_id, ip_address, user_agent, expires_at)
         VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING id`,
        [sess.user_id, sess.device_id, newRefresh.hash, sess.token_family_id, ip, userAgent, exp],
      );
      await client.query(
        `UPDATE user_sessions SET revoked_at = now(), replaced_by_session_id = $2 WHERE id = $1`,
        [sess.id, nextRes.rows[0]!.id],
      );

      const rolesRes = await client.query<{ name: string }>(
        `SELECT r.name FROM user_roles ur JOIN roles r ON r.id = ur.role_id WHERE ur.user_id = $1`,
        [sess.user_id],
      );
      await client.query('COMMIT');

      const access = signAccessToken(
        {
          userId: sess.user_id,
          sessionId: nextRes.rows[0]!.id,
          roles: rolesRes.rows.map((r) => r.name),
        },
        this.cfg.JWT_ACCESS_SECRET,
        this.cfg.JWT_ACCESS_TTL,
      );
      return {
        accessToken: access.token,
        expiresInSeconds: access.expiresInSeconds,
        refreshToken: newRefresh.raw,
      };
    } catch (err) {
      await client.query('ROLLBACK').catch(() => undefined);
      throw err;
    } finally {
      client.release();
    }
  }

  async logout(sessionId: string, userId: string): Promise<void> {
    await this.pool.query(
      `UPDATE user_sessions SET revoked_at = now() WHERE id = $1 AND user_id = $2 AND revoked_at IS NULL`,
      [sessionId, userId],
    );
  }

  async logoutAll(userId: string): Promise<void> {
    await this.pool.query(
      `UPDATE user_sessions SET revoked_at = now() WHERE user_id = $1 AND revoked_at IS NULL`,
      [userId],
    );
    await this.pool.query(
      `UPDATE user_devices SET revoked_at = now() WHERE user_id = $1 AND revoked_at IS NULL`,
      [userId],
    );
  }

  /** Real account erasure per SPEC.md §9 (deletes user + cascades sessions/devices/garage/saved/tickets). */
  async deleteAccount(userId: string, requestId: string): Promise<{ deleted: boolean }> {
    const client = await this.pool.connect();
    try {
      await client.query('BEGIN');
      const phoneRes = await client.query<{ phone_e164: string }>(`SELECT phone_e164 FROM users WHERE id = $1`, [userId]);
      if (phoneRes.rows[0]) {
        await client.query(`DELETE FROM otp_verification_attempts WHERE phone_e164 = $1`, [phoneRes.rows[0].phone_e164]);
      }
      await client.query(
        `INSERT INTO audit_logs (actor_user_id, action, entity_type, entity_id, request_id, metadata_json)
         VALUES (NULL, 'ACCOUNT_ERASED', 'user', $1, $2, '{}'::jsonb)`,
        [userId, requestId],
      );
      const del = await client.query(`DELETE FROM users WHERE id = $1`, [userId]);
      await client.query('COMMIT');
      return { deleted: (del.rowCount ?? 0) > 0 };
    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  }
}
