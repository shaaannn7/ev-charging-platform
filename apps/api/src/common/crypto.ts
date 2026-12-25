import crypto from 'node:crypto';

export interface AccessTokenClaims {
  sub: string;
  sid: string;
  roles: string[];
  typ: 'access';
  iss: string;
  aud: string;
  iat: number;
  exp: number;
  jti: string;
}

const TOKEN_ISSUER = 'evplatform-api';
const TOKEN_AUDIENCE = 'evplatform-clients';

function b64url(input: Buffer | string): string {
  return Buffer.from(input).toString('base64url');
}

function parseTtlSeconds(ttl: string): number {
  const m = ttl.match(/^(\d+)([smhd])$/);
  if (!m) return 900;
  const n = Number(m[1]);
  const unit = m[2];
  if (unit === 's') return n;
  if (unit === 'm') return n * 60;
  if (unit === 'h') return n * 3600;
  return n * 86400;
}

export function signAccessToken(
  payload: { userId: string; sessionId: string; roles: string[] },
  secret: string,
  ttl: string,
): { token: string; expiresInSeconds: number } {
  const now = Math.floor(Date.now() / 1000);
  const expiresInSeconds = parseTtlSeconds(ttl);
  const header = { alg: 'HS256', typ: 'JWT' };
  const claims: AccessTokenClaims = {
    sub: payload.userId,
    sid: payload.sessionId,
    roles: payload.roles,
    typ: 'access',
    iss: TOKEN_ISSUER,
    aud: TOKEN_AUDIENCE,
    iat: now,
    exp: now + expiresInSeconds,
    jti: crypto.randomUUID(),
  };
  const signingInput = `${b64url(JSON.stringify(header))}.${b64url(JSON.stringify(claims))}`;
  const sig = crypto.createHmac('sha256', secret).update(signingInput).digest('base64url');
  return { token: `${signingInput}.${sig}`, expiresInSeconds };
}

/**
 * Strict JWT verifier hardened against attacking-jwt vectors:
 * - Hard-pins alg === 'HS256' (rejects alg:none, None, NONE, RS256, ES256, etc.)
 * - Ignores kid, jku, x5u, jwk headers completely
 * - Uses crypto.timingSafeEqual on decoded signature bytes
 * - Enforces iss, aud, typ === 'access', iat, exp
 */
export function verifyAccessToken(token: string, secret: string): AccessTokenClaims | null {
  if (!token || typeof token !== 'string') return null;
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const [hPart, pPart, sPart] = parts as [string, string, string];
  if (!hPart || !pPart || !sPart) return null;

  let header: Record<string, unknown>;
  try {
    header = JSON.parse(Buffer.from(hPart, 'base64url').toString('utf8')) as Record<string, unknown>;
  } catch {
    return null;
  }
  if (header.alg !== 'HS256' || header.typ !== 'JWT') return null;

  const signingInput = `${hPart}.${pPart}`;
  const expectedSig = crypto.createHmac('sha256', secret).update(signingInput).digest();
  let suppliedSig: Buffer;
  try {
    suppliedSig = Buffer.from(sPart, 'base64url');
  } catch {
    return null;
  }
  if (expectedSig.length !== suppliedSig.length) return null;
  if (!crypto.timingSafeEqual(expectedSig, suppliedSig)) return null;

  let claims: Record<string, unknown>;
  try {
    claims = JSON.parse(Buffer.from(pPart, 'base64url').toString('utf8')) as Record<string, unknown>;
  } catch {
    return null;
  }

  const now = Math.floor(Date.now() / 1000);
  if (
    claims.typ !== 'access' ||
    claims.iss !== TOKEN_ISSUER ||
    claims.aud !== TOKEN_AUDIENCE ||
    typeof claims.sub !== 'string' ||
    typeof claims.sid !== 'string' ||
    !Array.isArray(claims.roles) ||
    typeof claims.exp !== 'number' ||
    typeof claims.iat !== 'number' ||
    claims.exp <= now ||
    claims.iat > now + 30
  ) {
    return null;
  }

  return claims as unknown as AccessTokenClaims;
}

export function generateRefreshToken(): { raw: string; hash: string } {
  const raw = crypto.randomBytes(48).toString('base64url');
  return { raw, hash: sha256Hex(raw) };
}

export function sha256Hex(value: string): string {
  return crypto.createHash('sha256').update(value).digest('hex');
}

export function hashOtpHmac(code: string, salt: string, secret: string): string {
  return crypto.createHmac('sha256', secret).update(`${salt}:${code}`).digest('hex');
}

export function timingSafeHexEqual(a: string, b: string): boolean {
  if (a.length !== b.length || !/^[0-9a-f]+$/i.test(a) || !/^[0-9a-f]+$/i.test(b)) {
    return false;
  }
  return crypto.timingSafeEqual(Buffer.from(a, 'hex'), Buffer.from(b, 'hex'));
}

export function encryptCredential(plaintextJson: string, base64Key: string): string {
  const key = Buffer.from(base64Key, 'base64');
  const normKey = key.length === 32 ? key : crypto.createHash('sha256').update(base64Key).digest();
  const iv = crypto.randomBytes(12);
  const cipher = crypto.createCipheriv('aes-256-gcm', normKey, iv);
  const enc = Buffer.concat([cipher.update(plaintextJson, 'utf8'), cipher.final()]);
  const tag = cipher.getAuthTag();
  return `${iv.toString('base64')}.${tag.toString('base64')}.${enc.toString('base64')}`;
}

export function decryptCredential(encoded: string, base64Key: string): string {
  const parts = encoded.split('.');
  if (parts.length !== 3) throw new Error('Invalid encrypted credential payload');
  const [ivB64, tagB64, ctB64] = parts as [string, string, string];
  const key = Buffer.from(base64Key, 'base64');
  const normKey = key.length === 32 ? key : crypto.createHash('sha256').update(base64Key).digest();
  const decipher = crypto.createDecipheriv('aes-256-gcm', normKey, Buffer.from(ivB64, 'base64'));
  decipher.setAuthTag(Buffer.from(tagB64, 'base64'));
  return Buffer.concat([decipher.update(Buffer.from(ctB64, 'base64')), decipher.final()]).toString('utf8');
}

/** Normalize Indian/international phone numbers to strict E.164 (default +91). */
export function normalizePhoneE164(raw: string): string {
  const trimmed = raw.trim().replace(/[\s()-]/g, '');
  if (/^\+[1-9]\d{7,14}$/.test(trimmed)) return trimmed;
  if (/^[6-9]\d{9}$/.test(trimmed)) return `+91${trimmed}`;
  if (/^91[6-9]\d{9}$/.test(trimmed)) return `+${trimmed}`;
  throw new Error('INVALID_PHONE_E164');
}

export function redactPhone(phone: string): string {
  if (phone.length < 5) return '***';
  return `${phone.slice(0, 3)}****${phone.slice(-3)}`;
}
