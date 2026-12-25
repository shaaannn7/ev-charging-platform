# Security Policy — `[BRAND_NAME]`

> **Note:** Controls implemented in this repository are engineering safeguards, not formal legal compliance certification (`[TBD: REQUIRES HUMAN VERIFICATION]`).

## Supported Scope
Only this project's own local, test, staging, and production deployments are in scope for security testing. **Never** run scanners, fuzzers, or security testing tools against third-party CPO, aggregator, or competitor systems.

## Reporting a Vulnerability
Do **not** open public GitHub issues for security vulnerabilities. Contact the maintainers privately (`[TBD: configure real security contact email before public launch — placeholder: security@example.invalid]`).

## Non-Negotiable Security Defaults (`SPEC.md` §9)
- **OTP safety:** Salted HMAC digest only (never plaintext OTPs in DB/logs), 5-min expiry, 5 max attempts, resend cooldown, per-phone and per-IP rate limits, E.164 normalization (default `+91`).
- **Production boot guard:** The API refuses to start when `NODE_ENV=production` and `OTP_PROVIDER=sandbox`.
- **Tokens & sessions:** Short-lived JWT access tokens (`15m`), rotating hashed refresh tokens with reuse detection, device revocation, true account erasure (`DELETE /api/v1/auth/account`).
- **RBAC:** Every `/api/v1/admin/*` route enforces admin role checks server-side (non-admins receive HTTP `403`).
- **Secrets & encryption:** Zero secrets committed (`.env` gitignored). Provider credentials encrypted at rest (AES-256-GCM) and never serialized in API responses or Pino logs.
- **SQL & input safety:** Parameterized queries only, strict DTO validation, capped pagination, no stack traces or SQL text in HTTP error envelopes.
- **Uploads & EXIF:** Report evidence restricted by MIME/size allowlist, decoded and re-encoded with EXIF metadata (including GPS) stripped before S3-compatible storage.
- **Outbound requests (SSRF):** OCPI sync clients validate URLs against configured scheme/host allowlists and block private/metadata IP ranges outside explicitly allowlisted local sandbox mocks.
- **Location privacy:** Foreground location only with manual search fallback; zero background tracking.
- **Local infrastructure:** Docker Compose binds DB, Redis, and S3 ports to `127.0.0.1` only.
- **Manual production releases:** CI validates, scans, tests, and builds; production deployment is manual only.
