import { z } from 'zod';

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'staging', 'production']).default('development'),
  APP_ENV: z.enum(['local', 'test', 'staging', 'production']).default('local'),
  API_PORT: z.coerce.number().int().min(1).max(65535).default(4000),
  DATABASE_URL: z.string().min(1),
  REDIS_URL: z.string().min(1),
  OTP_PROVIDER: z.enum(['sandbox', 'sms_gateway']).default('sandbox'),
  OTP_HMAC_SECRET: z.string().min(16).default('dev_only_otp_hmac_secret_change_me'),
  OTP_TTL_SECONDS: z.coerce.number().int().min(60).max(900).default(300),
  OTP_MAX_ATTEMPTS: z.coerce.number().int().min(1).max(10).default(5),
  OTP_RESEND_COOLDOWN_SECONDS: z.coerce.number().int().min(10).max(600).default(60),
  JWT_ACCESS_SECRET: z.string().min(16).default('dev_only_jwt_access_secret_change_me'),
  JWT_REFRESH_SECRET: z.string().min(16).default('dev_only_jwt_refresh_secret_change_me'),
  JWT_ACCESS_TTL: z.string().default('15m'),
  JWT_REFRESH_TTL_DAYS: z.coerce.number().int().min(1).max(90).default(30),
  CREDENTIALS_ENCRYPTION_KEY: z.string().min(16).default('ZGV2LW9ubHktMzItYnl0ZS1rZXktY2hhbmdlLW1lISE='),
  ALLOWED_ORIGINS: z.string().default('http://127.0.0.1:3000,http://localhost:3000'),
  S3_ENDPOINT: z.string().optional(),
  S3_BUCKET_EVIDENCE: z.string().default('ev-report-evidence'),
  S3_ACCESS_KEY: z.string().optional(),
  S3_SECRET_KEY: z.string().optional(),
  OCPI_SANDBOX_ENABLED: z
    .string()
    .default('true')
    .transform((v) => v === 'true'),
  OCPI_OUTBOUND_ALLOWLIST: z.string().default('127.0.0.1,localhost'),
  BRAND_DISPLAY_NAME: z.string().default('[BRAND_NAME]'),
});

export type AppConfig = z.infer<typeof envSchema>;

/**
 * Validates runtime environment and enforces the non-negotiable SPEC.md §9 boot guard:
 * Production MUST refuse to boot if OTP_PROVIDER=sandbox.
 */
export function loadAndValidateConfig(env: NodeJS.ProcessEnv = process.env): AppConfig {
  const parsed = envSchema.safeParse(env);
  if (!parsed.success) {
    const issues = parsed.error.issues.map((i) => `${i.path.join('.')}: ${i.message}`).join('; ');
    throw new Error(`Invalid environment configuration: ${issues}`);
  }
  const cfg = parsed.data;
  assertProductionSafe(cfg);
  return cfg;
}

export function assertProductionSafe(cfg: Pick<AppConfig, 'NODE_ENV' | 'APP_ENV' | 'OTP_PROVIDER' | 'JWT_ACCESS_SECRET' | 'JWT_REFRESH_SECRET' | 'OTP_HMAC_SECRET'>): void {
  const isProd = cfg.NODE_ENV === 'production' || cfg.APP_ENV === 'production';
  if (isProd && cfg.OTP_PROVIDER === 'sandbox') {
    throw new Error('FATAL: Refusing to boot in production with OTP_PROVIDER=sandbox (SPEC.md §9).');
  }
  if (isProd) {
    const devMarkers = ['dev_only_', 'CHANGE_ME_'];
    for (const [key, val] of Object.entries({
      JWT_ACCESS_SECRET: cfg.JWT_ACCESS_SECRET,
      JWT_REFRESH_SECRET: cfg.JWT_REFRESH_SECRET,
      OTP_HMAC_SECRET: cfg.OTP_HMAC_SECRET,
    })) {
      if (devMarkers.some((m) => val.includes(m)) || val.length < 32) {
        throw new Error(`FATAL: ${key} is insecure or shorter than 32 chars in production.`);
      }
    }
  }
}
