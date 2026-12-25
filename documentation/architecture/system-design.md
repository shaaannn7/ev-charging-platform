# System Design — `[BRAND_NAME]` Modular Monolith

> **Status:** Phase 0 Baseline Architecture (no application code exists yet). Aligned to `SPEC.md` §4–§10 and §12.  
> **Brand rule:** Runtime branding and application ID come exclusively from `packages/brand-config` (`[BRAND_NAME]` placeholder until approved).

## 1. Architectural Style
**Single `pnpm` monorepo, modular monolith — no microservices.**  
One deployable NestJS REST API (`apps/api`) serves both the Android-first Flutter client (`apps/mobile`) and the Next.js admin console (`apps/admin`), sharing contracts and pure compatibility logic via workspace packages. Background sync/freshness/cleanup jobs run in BullMQ workers backed by Redis within the same codebase.

```mermaid
flowchart TB
  subgraph Clients
    M["apps/mobile (Flutter / Android-first)"]
    A["apps/admin (Next.js App Router)"]
  end

  subgraph SharedPackages["Shared Workspace Packages"]
    BC["packages/brand-config (Dart + TS tokens)"]
    ST["packages/shared-types (OpenAPI-derived DTOs)"]
    CP["packages/compatibility (Pure TS engine)"]
  end

  subgraph Backend["apps/api (NestJS Modular Monolith, REST /api/v1)"]
    CTRL["Thin Controllers + DTO Validation + RBAC + X-Request-Id"]
    SVC["Domain Services (Auth, Users, Vehicles, Chargers, Compatibility, Reports, Admin)"]
    OCPI["OCPI 2.2.1 Module (src/integrations/ocpi/v221)"]
    ADP["Adapter Layer (ChargingProvider, OTP, Maps/Geocoding, AI[V1.5], Payments[V2])"]
    WRK["BullMQ Workers (Discovery, Tariffs, Availability, Dedup, Freshness, Health)"]
  end

  subgraph DataInfra["Infrastructure (Docker Compose / Prod Managed)"]
    PG["PostgreSQL 16 + PostGIS (GEOGRAPHY Point,4326 + GiST)"]
    RD["Redis (Cache, Rate Limits, BullMQ)"]
    S3["S3-Compatible Object Storage (Report Evidence, EXIF-stripped)"]
  end

  subgraph External["External / Sandbox Providers"]
    CPO["CPO / Aggregator APIs (SANDBOX mock in V1)"]
    SMS["OTP Delivery Provider (SANDBOX in dev; blocked in prod)"]
    MAP["Map & Geocoding Provider (Google / Mappls / OSM — TBD Phase 3)"]
  end

  M --> BC
  M --> CTRL
  A --> BC
  A --> ST
  A --> CTRL
  M -. "generated contract" .-> ST
  CTRL --> SVC
  SVC --> CP
  SVC --> PG
  SVC --> RD
  SVC --> S3
  SVC --> ADP
  WRK --> ADP
  WRK --> PG
  WRK --> RD
  ADP --> OCPI
  OCPI --> CPO
  ADP --> SMS
  ADP --> MAP
```

## 2. Planned Monorepo Layout (`SPEC.md` §4)
Created starting in **Phase 3** (not yet scaffolded in Phase 0):

```text
ev-charging-platform/
├── apps/
│   ├── mobile/          # Flutter stable, Material 3, Riverpod, GoRouter, Dio, Freezed
│   ├── api/             # Node LTS, strict TypeScript, NestJS, REST /api/v1, OpenAPI, BullMQ, Pino
│   └── admin/           # Next.js App Router, Tailwind, shadcn/Radix, TanStack Query, RHF, Zod
├── packages/
│   ├── brand-config/    # [BRAND_NAME], configurable app ID, AMOLED tokens (TS + Dart)
│   ├── shared-types/    # OpenAPI-generated types, API envelopes, enums
│   └── compatibility/   # Pure TS compatibility engine (100% branch coverage gate)
├── infra/
│   ├── docker/          # Local Compose (non-conflicting ports), Dockerfiles
│   └── backups/         # Encrypted backup & restore scripts (dumps gitignored)
├── .github/workflows/   # CI lint, scan, test, build (prod release manual only)
└── documentation/       # prd, architecture, api, database, integrations, security, testing,
                         # deployment, research, startup, decisions, changelog, BLOCKERS.md
```

## 3. NestJS Module Boundaries (`apps/api`)
Strict rule: **thin controllers, business rules in services, no circular module dependencies.**

| Module | Release Tier | Responsibilities |
|---|---|---|
| `identity` / `auth` | V1 | `OtpDeliveryAdapter`, OTP request/verify (HMAC/salted hash, 5-min TTL, 5 attempts, cooldown, E.164 `+91`), JWT access + rotating hashed refresh tokens with reuse detection, device sessions, account erasure, **production boot guard rejecting `OTP_PROVIDER=sandbox`** |
| `users` | V1 | Profile CRUD, preferences, data export, session list, user garage (`user_vehicles`, single primary) |
| `rbac` | V1 | Roles, permissions, guards protecting every `/admin/*` endpoint (`403` for non-admin) |
| `vehicles` | V1 | Manufacturers, models, variants, specs, connector standards (`BATTERY_SWAP` modelled as service type, never a connector), verification status |
| `chargers` | V1 | Canonical charging stations, EVSEs, connectors, tariffs, operating hours, access restrictions, pilot regions, PostGIS `ST_DWithin` nearby/search |
| `availability` | V1 | Current + history statuses, original provider status preserved, freshness classification (`LIVE`, `RECENTLY_UPDATED`, `OUTDATED`, `USER_REPORTED`, `UNVERIFIED`), never maps `UNKNOWN` → `AVAILABLE` |
| `compatibility` | V1 | Wraps pure TS `packages/compatibility` engine with DB lookups; never recommends incompatible chargers |
| `saved-stations` | V1 | Auth-gated bookmarks |
| `community` | V1 | User reports, evidence upload (MIME/size validation, EXIF stripping → S3), duplicate flags, moderation queue, qualitative reliability indicators, feedback, support tickets |
| `integrations` | V1 | `ChargingProviderAdapter`, OCPI 2.2.1 (`src/integrations/ocpi/v221/` — `versions`, `credentials`, `locations`, `tariffs` in V1; no OCPP server), dedup scoring (uncertain matches queued for admin review) |
| `sync` | V1 | BullMQ queues for discovery, details, tariffs, availability, health, dedup, freshness; rate limiters, circuit breakers, sync logs |
| `admin` | V1 | Real-data metrics dashboard, station CRUD & merge queue, vehicle approval, operator/sync monitor (secrets redacted), moderation, audit log |
| `health` | V1 | `GET /api/v1/health` checking PostgreSQL, Redis, BullMQ queues |
| `routes` | V1.5 | Route planning using vehicle usable kWh, SoC bounds, Wh/km, charger power, tariffs, freshness (outputs labelled estimates) |
| `ai` | V1.5+ | Provider-adapter AI helpers grounded strictly in backend data (never invents availability/price/compatibility) |
| `notifications` | V1.5 | FCM adapter and user preferences |
| `payments` / `sessions` | V2 | Partner-gated interfaces, idempotency, signed webhook verification, state machine (`PENDING`, `AUTHORIZED`, `ACTIVE`, `COMPLETED`, `FAILED`, `CANCELLED`, `REFUND_PENDING`), reconciliation |

## 4. Adapter Pattern & External Boundaries
Per `SPEC.md` §0 rule 5 and §6:
- **`ChargingProviderAdapter`:** Handles auth, rate limits, exponential backoff, pagination, mapping, timeouts, error normalization, redacted logs, and sync checkpoints. Optional V2 methods (`startSession?`, `stopSession?`) called only when capabilities allow.
- **`OtpDeliveryAdapter`:** `sandbox` adapter permitted only outside `NODE_ENV=production`. Startup fails hard if `NODE_ENV=production` and `OTP_PROVIDER=sandbox`.
- **Map & Geocoding Adapter:** Decouples UI/API from Google Maps, Mappls, or OSM pending Phase 3 comparison (coverage, geocoding, routing, pricing, license/caching terms, Flutter performance).
- **Object Storage Adapter:** S3-compatible interface (local RustFS/MinIO-compatible container in Compose; managed S3-compatible in staging/prod).
- **AI Adapter (V1.5+) & Payment Adapter (V2):** Defined behind strict interfaces; no live external calls until authorized credentials exist.

## 5. Data & Spatial Architecture (Summary)
- PostgreSQL 16 + PostGIS (`postgis/postgis:16-3.5-alpine` candidate — verify exact image pin in Phase 3; source: Docker Hub official `postgis/postgis` docs).
- UUID primary keys, `timestamptz` UTC, strict foreign keys & checks, unique `(provider_id, external_id)`, soft deletes where audit needs them.
- Provenance required on external/station/spec/tariff records: `source_type`, `source_name`, `verified_at`, `freshness_status`. Dev seeds tagged `DEV_SEED_UNVERIFIED`.
- Location column: `GEOGRAPHY(Point,4326)` with **GiST** index; DB checks reject `(0,0)` and out-of-India sanity bounds (exact bounding box finalized in Phase 4 migrations).
- Raw provider payloads stored separately and **only** where contract/privacy rules allow.
- Retention policy defined per table in Phase 4.
- ORM choice (`Drizzle` vs `TypeORM`) with reversible SQL migrations tracked in [ADR-0001](../decisions/ADR-0001-stack-and-orm.md).

## 6. API Contract Standards (`SPEC.md` §7)
- Prefix: `/api/v1`
- Success envelope: `{ "data": ..., "meta": ..., "requestId": "..." }`
- Error envelope: `{ "error": { "code": "...", "message": "...", "details": ... }, "requestId": "..." }` (zero stack traces or SQL text)
- Correlation: `X-Request-Id` propagated across Mobile Dio, API Pino logs, BullMQ jobs, and Admin TanStack Query
- Strict DTO validation, capped pagination, tiered rate limits (stricter on OTP and auth endpoints), OpenAPI spec exported to `packages/shared-types`.

## 7. Security & Privacy Architecture (`SPEC.md` §9)
- Foreground location only on mobile with manual search fallback; **zero background tracking**.
- TLS everywhere outside local loopback; provider credentials encrypted at rest and never returned in API responses or logs.
- Parameterized SQL only; CSP/XSS/CSRF protections for Admin; upload MIME/size validation + EXIF stripping; immutable audit logs; dependency and secret scans in CI.
- Short-lived JWT access tokens + rotating hashed refresh tokens with reuse detection; device listing & revocation; true account erasure.
- Compliance controls (DPDP, consumer e-commerce rules, Play Store data/deletion policies, Ministry of Power EV guidelines, RBI PA & GST for V2) are **engineering controls, not legal compliance** (`[TBD: REQUIRES HUMAN VERIFICATION]`).

## 8. Local Development Port Allocation Plan (Non-Conflicting)
Audited 2026-12-25: 12 running unrelated Docker containers occupy `3001`, `5173`, `5432`, `5433`, `6379`, `6380`, `6381`, `8000`, `9000`, `9001`, `20128–20129`, `20132`. Proposed configurable `.env` defaults for Phase 3 Compose:

| Service | Container Port | Proposed Host Port | Env Var Override |
|---|---|---|---|
| PostgreSQL 16 + PostGIS | `5432` | **`5442`** | `POSTGRES_HOST_PORT` |
| Redis | `6379` | **`6389`** | `REDIS_HOST_PORT` |
| S3-compatible API / Console | `9000` / `9001` | **`9010` / `9011`** | `S3_API_HOST_PORT` / `S3_CONSOLE_HOST_PORT` |
| NestJS API (`apps/api`) | `4000` | **`4000`** | `API_PORT` |
| Next.js Admin (`apps/admin`) | `3000` | **`3000`** | `ADMIN_PORT` |
| OCPI 2.2.1 Mock Server (Phase 9) | `4010` | **`4010`** | `OCPI_MOCK_PORT` |

*(Re-check free ports right before Phase 3 `docker compose up`.)*

## 9. Environments & Deployment Flow
- Separate environments and secrets: `local`, `test`, `staging`, `production`.
- CI runs lint, typecheck, secret/dependency scans, unit/integration/E2E tests, and builds on PRs/main.
- Production releases are **manual only**.
- Observability targets: API latency, error rates, DB health/slow queries, BullMQ queue depth, sync failures, freshness decay, OTP abuse spikes, mobile crashes.

## 10. Key Performance & Reliability Targets (`SPEC.md` §8, §11, §12)
- Geo nearby query (`EXPLAIN ANALYZE` confirms GiST index scan): **10k station rows p95 `<300 ms`**.
- Cached API responses: **p95 `<500 ms`**.
- Mobile targets **4–6 GB RAM Android devices**; isolate map rebuilds, cluster markers, paginate, debounce searches, cache locally, survive offline/3G/GPS-off/permission-denied/process-death/battery-saver states.
