# Phase 11 — Security Hardening, Audit & Compliance Checklist (`[BRAND_NAME]`)

- **Date:** 2026-12-25 (IST)
- **Scope:** Local/repo security audit ONLY (zero third-party CPO or competitor scanning).
- **Skill gap note (`BLK-007`):** `static-analysis` skill is missing from local skills dir; compensated with targeted static pattern scan, `pnpm audit --audit-level=high`, manual OWASP/JWT/SSRF review, and Vitest security tests.

## Verified Hardening Evidence (2026-12-25)

| Check | Result | Evidence |
|---|---|---|
| Dependency vulnerability scan (`pnpm audit --audit-level=high`) | **PASS** | `No known vulnerabilities found` |
| Supply-chain build script lock (`pnpm-workspace.yaml`) | **PASS** | Only `esbuild` approved; `@scarf/scarf` telemetry & `msgpackr-extract` denied |
| Static dangerous sink scan (`dangerouslySetInnerHTML`, `eval(`, `new Function`, `child_process`, `rejectUnauthorized: false`) | **PASS** | `0` hits in `apps/api/src`, `apps/admin/src`, `packages/` |
| Committed secret pattern scan | **PASS** | `0` hits (`.env` gitignored) |
| Production OTP boot guard (`NODE_ENV=production` + `OTP_PROVIDER=sandbox`) | **PASS** | Tested in `apps/api/test/phase4.spec.ts` |
| JWT hardening (`alg:none` case variants, `RS256` swap, flipped byte, secret mismatch) | **PASS** | Hard-pinned `HS256` + `timingSafeEqual` + `iss`/`aud`/`typ`/`exp` |
| Refresh token rotation & reuse detection | **PASS** | Reusing rotated token revokes whole family & writes `audit_logs` |
| RBAC on ALL 12 `/api/v1/admin/*` routes | **PASS** | `401` unauthenticated, `403` for `USER` (`phase10-rbac-e2e.spec.ts`) |
| SSRF outbound guard (metadata, RFC1918, loopback, hex/decimal IP, userinfo, `file:`/`gopher:`, `redirect: 'error'`) | **PASS** | Tested in `apps/api/test/phase8-9.spec.ts` |
| Evidence upload safety (magic-byte MIME, `<=5 MB`, lossless EXIF/GPS stripping) | **PASS** | Tested on synthetic JPEG/PNG with fake GPS bytes |
| PostGIS coordinate validation (`(0,0)` & out-of-India bounds) | **PASS** | Enforced at both API & PostgreSQL `CHECK` levels |
| Encrypted backup & restore drill (AES-256-CBC PBKDF2 200k + SHA-256) | **PASS** | Restored to `ev_restore_verify`: `src=4|10|9 dst=4|10|9` |
| PostGIS geo discovery p95 (10,004 rows) | **PASS** | `p50=1.10ms / p95=2.29ms / p99=5.28ms` via `idx_charging_stations_geo` |
| Open critical/high findings | **0** | Note: Mobile runtime resilience tests (Journeys 1–2 on Android) await `BLK-002`/`BLK-003` |

## Remaining Hardening Recommendations (Before Public Production)
- Add `@fastify/rate-limit` or Redis-backed global tiered rate limiter middleware across **all** routes (OTP already has per-IP + per-phone + cooldown Redis rate limits).
- Add automated `semgrep` / SAST job in GitHub Actions once CI repository remote is connected.
- Pin GitHub Actions (`actions/checkout`, `pnpm/action-setup`, `actions/setup-node`) to immutable commit SHAs.
- Execute real **Android device** resilience tests (3G throttling, offline, GPS off, permission denied, backgrounding, process death, battery saver) once Flutter SDK is installed (`BLK-002`).

## Compliance & Privacy Checklist (`[TBD: REQUIRES HUMAN VERIFICATION]`)
> **Controls are NOT legal compliance.** Legal counsel must review before Beta/Launch.

- [ ] **DPDP Act (India):** Notice, explicit consent, purpose limitation, data export (`GET /users/me/export`), erasure (`DELETE /auth/account`), grievance officer contact.
- [ ] **Consumer E-Commerce Rules (India):** Platform role disclosures, seller/CPO liability disclaimers, grievance redressal SLA.
- [ ] **Google Play Data Safety & Account Deletion Policy:** Declare foreground location only (no background tracking), phone number (OTP), user-submitted photos (EXIF stripped); provide in-app **and** web deletion request URL.
- [ ] **Ministry of Power EV Guidelines (Sept 2024) & BSS Guidelines (Jan 2025):** Align terminology, safety disclaimers, and interoperability readiness.
- [ ] **RBI Payment Aggregator (PA) & GST (V2 ONLY):** Do **not** collect funds on behalf of CPOs until legal counsel confirms PA/partner eligibility.
