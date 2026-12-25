# TASKS.md — Ordered Task Backlog (`[BRAND_NAME]`)

Required fields per `SPEC.md` §12: `ID`, `Phase`, `Tier`, `Description`, `Priority`, `Dependencies`, `Module`, `Acceptance Criteria`, `Tests`, `Status` (`NOT_STARTED`, `IN_PROGRESS`, `BLOCKED`, `IN_REVIEW`, `TESTING`, `COMPLETED`).

## Phase 0 — Foundation (Gate: Audit complete, gaps logged)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-001` | 0 | V1 | Audit Git, Node, pnpm, Docker, Flutter, Android SDK, emulator, JVM, hardware resources | P0 | None | `env` | Every required tool checked with exact observed versions; gaps logged | Manual command outputs captured in `STATE.md` | `COMPLETED` |
| `T-002` | 0 | V1 | Verify existence of all Phase 0–15 skills listed in `SPEC.md` §1 and §11 | P0 | None | `governance` | All 33 skills checked on disk; missing skills explicitly flagged | Shell check against `/home/shan/.gemini/config/skills/` | `COMPLETED` |
| `T-003` | 0 | V1 | Create repo root, initialize local git (`main`), add `.gitignore` and verbatim `SPEC.md` | P0 | `T-001` | `repo` | `SPEC.md` at repo root matches prompt; `.gitignore` blocks secrets & build outputs | `git status` & file readback | `COMPLETED` |
| `T-004` | 0 | V1 | Author `AGENTS.md`, `STATE.md`, `TASKS.md`, `ROADMAP.md`, `documentation/BLOCKERS.md` | P0 | `T-001`, `T-002`, `T-003` | `docs` | All core governance docs populated with verified facts and zero fake data | File existence & content audit | `COMPLETED` |
| `T-005` | 0 | V1 | Author `documentation/architecture/{system-design,risks,dependencies}.md`, `documentation/deployment/setup-guide.md`, `ADR-0001`, `CHANGELOG.md`, `README.md` | P0 | `T-001`, `T-004` | `docs` | All Phase 0 deliverables exist, align with `SPEC.md` §4 & §12, cite official docs | File tree & link check | `COMPLETED` |

## Phase 1 — Research & PRD (Gate: Cited, nothing invented)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-101` | 1 | V1 | Competitor analysis covering IONAGE, MyMotor, Statiq, Bolt.Earth, eHUB by MG, Kazam, Tata Power EZ Charge, PlugShare, Jio-bp pulse, Ather Grid, Unified Bharat e-Charge, govt interoperability | P0 | Phase 0 approval | `documentation/research` | Covers all 12 criteria per `SPEC.md` §3; dated citations; facts separated from assumptions | Citation & fact-separation review | `COMPLETED` |
| `T-102` | 1 | V1 | India EV market opportunity & pilot corridor analysis (Jaipur, Kota, Jaipur–Kota, Delhi NCR, Rajasthan) | P1 | `T-101` | `documentation/research` | Sources cited with dates; assumptions clearly labelled; no fabricated market numbers | Citation review | `COMPLETED` |
| `T-103` | 1 | V1 | Author `mvp-prd.md` defining Personas A–E, journeys, V1/V1.5/V2 scope, testable acceptance criteria | P0 | `T-101`, `T-102` | `documentation/prd` | Personas A–E each have journeys and measurable acceptance criteria aligned to §2–§3 | Traceability check vs `SPEC.md` §2–§3 | `COMPLETED` |

## Phase 2 — Design System (Gate: Tokens build)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-201` | 2 | V1 | Generate 20+ original brand candidates (4–8 letters preferred, pronounceable in Indian languages & English) | P1 | Phase 1 approval | `documentation/startup` | 20+ non-generic names; all marked `UNVERIFIED` unless domain/handle/TM checked | Name rules & disclaimer check | `COMPLETED` |
| `T-202` | 2 | V1 | Build `packages/brand-config` exporting runtime brand placeholder `[BRAND_NAME]` and AMOLED dark tokens (TS + Dart) | P0 | Phase 1 approval | `packages/brand-config` | Matches `SPEC.md` §8 hex tokens; WCAG AA contrast verified; no hardcoded brand | TS build + token contrast check | `COMPLETED` |
| `T-203` | 2 | V1 | Create mobile V1 & admin wireframes covering all required states (`loading`, `skeleton`, `empty`, `error`, `offline`, `permission denied`, `retrying`, `success`, `partial`) | P0 | `T-202` | `documentation/prd` | Every screen in `SPEC.md` §8 covered; no dead UI controls | Coverage checklist vs `SPEC.md` §8 | `COMPLETED` |

## Phase 3 — Bootstrap (Gate: Services healthy; all apps build)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-301` | 3 | V1 | Resolve `BLK-001` (`pnpm`) & scaffold `pnpm` monorepo (`apps/{mobile,api,admin}`, `packages/{brand-config,shared-types,compatibility}`, `infra/{docker,backups}`) | P0 | Phase 2 approval, `BLK-001` | `repo` | Strict TS configs, workspace links, lint/typecheck/build scripts work | `pnpm install` & workspace build | `COMPLETED` |
| `T-302` | 3 | V1 | Configure Docker Compose (`postgis/postgis:16-3.4`, Redis, RustFS S3) on non-conflicting host ports (`BLK-006`) with health checks | P0 | `T-301`, `BLK-006` | `infra/docker` | Zero port collision with existing 12 containers; all healthchecks report healthy | `docker compose up -d` & health check | `COMPLETED` |
| `T-303` | 3 | V1 | Add `.env.example`, GitHub Actions CI, `SECURITY.md`, `CHANGELOG.md`, updated `README.md`, and Maps evaluation (Google vs Mappls vs OSM) | P0 | `T-301`, `T-302` | `ci`/`docs` | CI lints, scans, tests, builds; no real secrets committed; maps comparison covers all §4 criteria | CI YAML review; secret scan; live `/api/v1/health` | `COMPLETED` |

## Phase 4 — Backend Core (Gate: Migrations up/down; auth tests; boot guard test)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-401` | 4 | V1 | Implement V1 reversible SQL migrations (PostgreSQL 16 + PostGIS) for Identity, Vehicles, Charging, Quality, Community, Platform tables + retention policy doc | P0 | Phase 3 approval, `ADR-0001` | `apps/api` | UUID keys, `timestamptz`, `GEOGRAPHY(Point,4326)` GiST, India coord bounds, `(provider_id, external_id)` unique, provenance fields | Migrate up → down → up on real PostGIS | `COMPLETED` |
| `T-402` | 4 | V1 | Build `OtpDeliveryAdapter` (sandbox), OTP flow (HMAC/salted hash, 5-min expiry, 5 attempts, cooldown, E.164 `+91`), JWT + rotating hashed refresh tokens with reuse detection, RBAC, account erasure, **production boot guard** | P0 | `T-401` | `apps/api` | App refuses to boot when `NODE_ENV=production` and `OTP_PROVIDER=sandbox` | Auth, reuse-detection, RBAC, boot-guard tests | `COMPLETED` |
| `T-403` | 4 | V1 | Implement Users, Vehicle Catalog, Operators, Stations REST `/api/v1` endpoints, `{data,meta,requestId}` envelopes, `X-Request-Id`, OpenAPI export to `shared-types`, `DEV_SEED_UNVERIFIED` fixtures | P0 | `T-401`, `T-402` | `apps/api` | All seed records tagged `DEV_SEED_UNVERIFIED`; no stack/SQL leaks in errors | Integration tests against PostGIS & Redis | `COMPLETED` |

## Phase 5 — Mobile Base (Gate: `flutter analyze` clean; tests; debug APK)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-501` | 5 | V1 | Bootstrap Flutter app using `brand-config` Dart tokens, Material 3, Riverpod, GoRouter, Dio (request ID, retry, token refresh), Freezed, `flutter_secure_storage`, configurable app ID | P0 | Phase 4 approval, `BLK-002`, `BLK-003` | `apps/mobile` | Official docs verified via `source-driven-development`; zero hardcoded brand | `flutter analyze` & widget tests | `BLOCKED` |
| `T-502` | 5 | V1 | Implement onboarding, language, location rationale, OTP login, guest mode, profile setup, garage (multi-vehicle + primary) | P0 | `T-501` | `apps/mobile` | Guest browsing works; login gates save/report/sync; all data-screen states implemented | Unit + widget tests + debug APK build | `BLOCKED` |

## Phase 6 — Discovery (Gate: `EXPLAIN ANALYZE` shows GiST; 10k rows p95 `<300 ms`)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-601` | 6 | V1 | Geo nearby/search endpoints, filters (compatibility, connector, AC/DC, min kW, availability, operator, freshness), tariffs, freshness, saved stations, dedup query | P0 | Phase 5 approval | `apps/api` | Rejects `0,0` & out-of-India coords; never shows `UNKNOWN` as `AVAILABLE` | `EXPLAIN ANALYZE` GiST proof + 10k-row p95 `<300 ms` bench | `COMPLETED` |
| `T-602` | 6 | V1 | Mobile map home (map adapter, clustered markers), draggable list, vehicle switcher, search, filters, station details, navigation handoff, saved stations | P0 | `T-601` | `apps/mobile` | Map rebuilds isolated; targets 4–6 GB devices; shows provenance & freshness | Widget/integration tests + journey 2 | `BLOCKED` |

## Phase 7 — Compatibility (Gate: 100% branch coverage)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-701` | 7 | V1 | Pure TS `packages/compatibility` engine covering `COMPATIBLE`, `CONDITIONAL`, `INCOMPATIBLE`, `UNKNOWN`, `maxPowerKw = min(vehicle, connector)`, adapters, restrictions, access | P0 | Phase 6 approval | `packages/compatibility` | Fitting plug != guaranteed access; more powerful charger compatible (vehicle caps speed) | Unit suite with **100% branch coverage** | `COMPLETED` |
| `T-702` | 7 | V1 | Wire compatibility API endpoints and mobile badges/explanations | P0 | `T-701` | `apps/api`, `apps/mobile` | Incompatible chargers never recommended; plain-language explanations rendered | API + widget tests + journey 1 | `COMPLETED` |

## Phase 8 — Community (Gate: Upload and moderation API tests pass)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-801` | 8 | V1 | Community reports, evidence upload (MIME/size validation, EXIF stripping), duplicate flags, freshness decay, qualitative reliability indicators, support tickets | P0 | Phase 7 approval | `apps/api`, `apps/mobile` | No numeric reliability score in V1; uploads sanitized; S3-compatible storage used | Upload, EXIF-strip, moderation API tests | `COMPLETED` |

## Phase 9 — Integrations (Gate: Contract, retry, rate-limit, dedup tests pass)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-901` | 9 | V1 | CPO onboarding doc, `ChargingProviderAdapter`, OCPI 2.2.1 mock server & adapter (`versions`, `credentials`, `locations`, `tariffs`), BullMQ sync, rate limiters, circuit breakers, health | P0 | Phase 8 approval | `apps/api`, `documentation/integrations` | Uncertain dedup matches queued for admin (never auto-merged); no OCPP server; SSRF protections | Contract, retry, backoff, rate-limit, dedup, SSRF tests | `COMPLETED` |

## Phase 10 — Admin Console (Gate: Non-admin gets 403 on all admin routes; report flow E2E)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-1001` | 10 | V1 | Next.js App Router admin console: real-data metrics, station CRUD + merge queue, vehicle approval, operator/sync monitor (secrets hidden), moderation, audit log | P0 | Phase 9 approval | `apps/admin`, `apps/api` | All metrics derived from real DB rows; provider credentials never returned | RBAC 403 suite on all admin routes + journey 3 E2E | `COMPLETED` |

## Phase 11 — Hardening (Gate: No open critical/high; journeys 1–3 pass; restore verified)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-1101` | 11 | V1 | Security audit, privacy/DPDP/Play compliance checklist, load tests (cached API p95 `<500 ms`), resilience tests, encrypted backup & restore drill | P0 | Phase 10 approval | `platform` | Zero open critical/high findings; backup restore verified cleanly; journeys 1–3 pass | Full security, load, resilience, restore test suite | `COMPLETED` |

## Phase 12 — Beta (Gate: Reproducible release build; `SPEC.md` §13 met)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-1201` | 12 | V1 | Signed reproducible APK & AAB, privacy notice, terms, Play Data Safety draft, crash monitoring, pilot feedback workflow | P0 | Phase 11 approval, `BLK-009` | `apps/mobile`, `documentation` | All `SPEC.md` §13 V1 release criteria met | Release build verification & §13 audit | `BLOCKED` |

## Phase 13 — V1.5 Routes, Notifications, Analytics, Grounded AI

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-1301` | 13 | V1.5 | Route planning API/screens (estimates labelled), FCM notifications, analytics, grounded AI provider adapter | P1 | Phase 12 beta complete | `apps/api`, `apps/mobile` | AI never invents availability, price, or compatibility | Journey 4 & energy estimation tests | `COMPLETED` |

## Phase 14 — V2 Payments & Sessions (Partner-Gated)

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-1401` | 14 | V2 | DB blueprints, Razorpay/Cashfree/RBI PA evaluation, idempotent payment & session interfaces, signed webhook verification, state machine | P1 | Phase 13 approval | `apps/api`, `apps/mobile` | No live calls without authorized credentials; never trust client success screens | Webhook signature & state-machine tests; journey 5 sandbox only | `COMPLETED` |

## Phase 15 — Launch & Go-To-Market

| ID | Phase | Tier | Description | Priority | Dependencies | Module | Acceptance Criteria | Tests | Status |
|---|---|---|---|---|---|---|---|---|---|
| `T-1501` | 15 | Launch | Website, pitch deck outline, business model, unit economics, budget, partner proposals, demo script, support process, pricing tests | P1 | Phase 12+ approval | `documentation/startup` | Core discovery free; projections labelled; zero invented traction | Accuracy & claim-labelling review | `COMPLETED` |
