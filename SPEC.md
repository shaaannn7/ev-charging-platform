# SPEC: India-First Universal EV Charging Platform

## 0. How to use this file (read first)
Save as `SPEC.md` at the repo root. Each session, read §0–§2, `STATE.md`, `TASKS.md`, `AGENTS.md`, then only the sections listed for the current phase (§11).

**Mission:** one app to find, compare and navigate to EV chargers across networks, matched to the user's exact vehicle (2W, 3W, 4W). Android first (Flutter); iOS, web and B2B later. Act as the founding product and engineering team.

### Non-negotiable rules
1. **No fake data as real.** Never invent stations, availability, APIs, specs, tariffs, credentials, partnerships or traction. Station, spec and tariff records carry `source_type`, `source_name`, `verified_at`, `freshness_status`. Seeds are tagged `DEV_SEED_UNVERIFIED`.
2. **No dead UI.** Every rendered control works, or is not rendered.
3. **Compatibility first.** Never recommend an incompatible charger. Never show `UNKNOWN` as `AVAILABLE`.
4. **No hardcoded brand.** Use `[BRAND_NAME]`; runtime branding comes from `packages/brand-config`. Use a configurable placeholder application ID until the name is approved.
5. **External dependencies:** build the adapter interface and a labelled `SANDBOX` adapter, log it in `documentation/BLOCKERS.md`, continue unblocked work.
6. **One phase at a time.** Pass the gate, update `STATE.md` and `TASKS.md`, report, STOP for human approval.
7. Never weaken tests, ignore warnings, overwrite real `.env` files or silently remove features.

## 1. Skills protocol
- At the start of each phase, load the skills listed for it. In the report, state which were used.
- Confirm each skill exists first. If one is missing, say so; do not pretend to have used it.
- No Flutter or Android skill is installed. Verify Flutter APIs against official docs (`source-driven-development`). Do not apply Expo or React Native skills to Flutter.
- This spec overrides any skill advice that conflicts with it.
- Security testing skills run only against this project's own local or staging systems, never third-party CPO or competitor systems.
- **Every phase:** `planning-and-task-breakdown`, `incremental-implementation`, `verification-before-completion`; `systematic-debugging` on any failure.

## 2. Release tiers
- **V1:** auth, profile, garage, vehicle and connector data, compatibility, canonical charger DB, discovery, details, availability, tariffs, saved stations, community reports, support tickets, admin, sandbox OCPI.
- **V1.5:** route planning, notifications, analytics, grounded AI helpers. Only after V1 is in beta.
- **V2 (partner-gated):** sessions, payments, refunds, history, settlements. Interfaces only until real credentials exist.
- **Human-gated:** legal, trademark, commercial claims. Mark `[TBD: REQUIRES HUMAN VERIFICATION]`.

## 3. Product
**Principles:** accuracy over quantity; show provenance and freshness; swappable providers and maps; plain language for drivers; security before convenience.

**Differentiators:** variant-specific compatibility, reliability indicators, multi-network view, first-class 2W/3W, clear tariffs, community verification.

**Personas:** A scooter commuter; B car owner; C delivery rider (plug-in vs battery swap); D intercity traveller; E enthusiast. Each needs journeys and testable acceptance criteria.

**Pilot hypotheses:** Jaipur, Kota, Jaipur–Kota corridor, Delhi NCR, rest of Rajasthan. Design for all India; never imply coverage.

**Research:** IONAGE, MyMotor, Statiq, Bolt.Earth, eHUB by MG, Kazam, Tata Power EZ Charge, PlugShare, Jio-bp pulse, Ather Grid, Unified Bharat e-Charge and government interoperability work. For each: vehicle support, coverage, discovery, connector accuracy, live data, access, payments, tariffs, routing, community, user-reported weaknesses, our opening. Cite sources with dates; separate verified facts from assumptions.

**Brand:** 20+ original names, 4–8 letters preferred, pronounceable in Indian languages and English, not generic. Mark each `UNVERIFIED` unless domain, handle and trademark were checked.

## 4. Stack and layout
`pnpm` monorepo, modular monolith, no microservices.
```
apps/{mobile,api,admin}
packages/{brand-config,shared-types,compatibility}
infra/{docker,backups}   .github/workflows/   documentation/
```
- **Mobile:** Flutter stable, Material 3, Riverpod, GoRouter, Dio (request IDs, retry, token refresh), Freezed, flutter_secure_storage, local cache, map adapter, FCM (V1.5).
- **API:** Node LTS, strict TypeScript, NestJS, REST `/api/v1`, OpenAPI, PostgreSQL 16 + PostGIS, Drizzle or TypeORM (pick one) with reversible SQL migrations, Redis, BullMQ, JWT, RBAC, Pino.
- **Admin:** Next.js App Router, Tailwind, shadcn/Radix, TanStack Query, React Hook Form, Zod.
- **Infra:** Docker Compose, GitHub Actions, S3-compatible storage, health checks, encrypted backups.
- **Maps:** compare Google, Mappls and OSM (coverage, geocoding, routing, price, licence and caching terms, Flutter performance). Keep map and geocoding behind an adapter.
- Check maintenance, security and licence before adding a dependency.

## 5. Data model
UUID keys, `timestamptz` UTC, foreign keys and checks, unique `(provider_id, external_id)`, soft delete where audit needs it, provenance on external records, `GEOGRAPHY(Point,4326)` with GiST. Validate coordinates (reject `0,0`; India sanity bounds).

- **Identity:** users, user_sessions, user_devices, otp_verification_attempts, user_preferences, roles, permissions, user_roles
- **Vehicles:** manufacturers, vehicle_models, vehicle_variants, vehicles, connector_standards, vehicle_connectors, vehicle_specification_sources, user_vehicles
- **Charging:** operators, provider_credentials (encrypted, never returned), provider_locations, station_provider_mappings, charging_stations, evses, connectors, tariffs, tariff_components, station_operating_hours, charging_access_restrictions, pilot_regions
- **Quality:** availability_current, availability_history, provider_sync_logs, provider_health, data_quality_events
- **Community:** saved_stations, user_reports, report_evidence, report_moderation, user_feedback, support_tickets, notifications (V1.5)
- **V1.5:** saved_routes, route_searches, route_stops, route_estimates
- **V2 (blueprints only until Phase 14):** charging_sessions, session_events, payments, refunds, payment_webhooks, receipts, settlement_records
- **Platform:** audit_logs, feature_flags, app_configuration, integration_settings, admin_activity

Define retention for every table. Keep raw provider payloads separate, and store them only if contract and privacy rules allow.

Test: duplicate locations and stations, bad coordinates, missing connectors, conflicting or expired tariffs, stale availability, unverified specs.

## 6. Domain logic
### Vehicles
Variant-specific: make, model, variant, year, category (`TWO_WHEELER`, `THREE_WHEELER`, `FOUR_WHEELER`, `COMMERCIAL`), gross/usable kWh, AC and DC capability and max kW, voltage range, connectors with per-connector max kW, charging modes, restrictions, source URL, status (`VERIFIED`, `PARTIAL`, `UNVERIFIED`, `DEPRECATED`), updated_at. Multiple vehicles per user with one primary. Fixtures: Nexon EV, Tiago EV, ZS EV, XUV400, Kona, Ather 450/Rizta, iQube, Chetak, Ola S1 (all unverified until checked against OEM documents).

### Connectors
`CCS2`, `TYPE_2_AC`, `CHADEMO`, `GB_T_DC`, `BHARAT_AC_001`, `BHARAT_DC_001`, `LECCS` (verify the IS standard number), `IS_1293_16A_3PIN`, `PROPRIETARY_OEM`. Model separately: physical fit, AC/DC mode, protocol, power/voltage, adapter or portable charger need, access permission. `BATTERY_SWAP` is a service type, not a connector.

### Compatibility (`packages/compatibility`, pure TypeScript)
Check spec confidence, connector/adapter, mode, power and voltage, vehicle restrictions, station access.
- Status: `COMPATIBLE`, `CONDITIONAL`, `INCOMPATIBLE`, `UNKNOWN` (missing or unverified specs).
- Returns status, mode, `maxPowerKw = min(vehicle, connector)`, limitations, confidence, explanation.
- A more powerful charger is compatible; the vehicle caps the speed.
- A fitting plug does not guarantee access.
- 100% branch coverage.

### Aggregation
Sources: aggregators, direct CPOs, community/admin. All normalize into one canonical model; no per-operator consumer tables. Deduplicate using proximity (`ST_DWithin`), name, operator, address, EVSE IDs, connectors. Never auto-merge uncertain matches; queue them for admin.

```ts
export interface ChargingProviderAdapter {
  readonly providerKey: string;
  readonly isSandbox: boolean;
  getCapabilities(): Promise<ProviderCapabilities>;
  getLocations(cursor?: string): Promise<PaginatedProviderLocations>;
  getLocation(externalId: string): Promise<ProviderLocation | null>;
  getTariffs(externalId: string): Promise<ProviderTariff[]>;
  getAvailability(externalId: string): Promise<ProviderAvailability>;
  startSession?(request: StartSessionRequest): Promise<ProviderSession>; // V2
  stopSession?(sessionId: string): Promise<ProviderSession>;            // V2
}
```
Each adapter handles auth, rate limits, backoff, pagination, mapping, errors, timeouts, redacted logs and checkpoints. Call optional methods only if capabilities allow.

**OCPI 2.2.1** under `src/integrations/ocpi/v221/`: V1 has versions, credentials, locations, tariffs against a mock server. V2 adds tokens, sessions, commands, CDRs. Do not build an OCPP server.

**Sync (BullMQ):** discovery, details, tariffs, availability, health, dedup, freshness. Log start, end, received, processed, rejected, errors. Use rate limiters and circuit breakers.

### Availability
Status: `AVAILABLE`, `OCCUPIED`, `CHARGING`, `RESERVED`, `OUT_OF_ORDER`, `OFFLINE`, `UNKNOWN`. Keep original status and source/received/sync times. Freshness: `LIVE` (≤5 min or provider threshold), `RECENTLY_UPDATED` (≤60 min), `OUTDATED`, `USER_REPORTED`, `UNVERIFIED`. Reliability is qualitative in V1; no numeric score until validated.

## 7. API
Envelopes: `{data, meta, requestId}` and `{error:{code,message,details}, requestId}`. Strict DTOs, capped pagination, `X-Request-Id`, tiered rate limits, no stack traces or SQL in errors. Thin controllers; rules live in services. No circular dependencies. Every endpoint documented and exported to `shared-types`.

- **Auth:** POST `auth/otp/request`, `auth/otp/verify`, `auth/refresh`, `auth/logout`, `auth/logout-all`; DELETE `auth/account`
- **Users:** GET/PATCH `users/me`; GET `users/me/export`, `users/me/sessions`; CRUD `users/me/vehicles`
- **Catalog:** GET `vehicles/{manufacturers,models,variants}`, `vehicles/:id[/connectors]`
- **Chargers:** GET `chargers/{nearby,search}`, `chargers/:id[/connectors|availability|tariffs]`
- **Saved:** GET `saved-stations`; POST/DELETE `saved-stations/:id`
- **Compatibility:** POST `compatibility/check`; GET `compatibility/{vehicle,station}/:id`
- **Reports:** GET/POST `chargers/:id/reports`; GET `users/me/reports`
- **Support:** GET/POST `support/tickets`
- **Admin (RBAC on all):** dashboard, stations, stations/merge, vehicles, operators, reports, integrations, sync-logs, pilot-regions, audit-logs
- **Health:** GET `health` (DB, Redis, queues)
- **V1.5:** POST `routes/plan`; GET `routes/:id`; POST `routes/:id/save`
- **V2:** `sessions` (create, read, start, stop), `payments`, `payments/webhooks/:provider`, `refunds`

## 8. Mobile and admin UX
**Design:** premium AMOLED dark, minimal, WCAG AA; no neon glow or heavy blur over maps.
Tokens: bg `#090A0C`, surface `#121418`, elevated `#1A1D22`, text `#F5F6F7`, muted `#9299A3`, accent `#8AE0A3`, warning `#F5B95C`, error `#F07878`, border `#272C33`.

**V1 screens:** splash, welcome, intro, language, location rationale, login, OTP, profile setup; map home, nearby sheet, vehicle switcher, search, filters (compatibility, connector, AC/DC, min kW, availability, operator, freshness), map/list; garage, add make/model/variant, vehicle and connector details, primary setting; station details, connectors, compatibility, tariff and availability sheets, navigation handoff, saved; report category, evidence, confirmation, history; profile, notification preferences, language, privacy, support, terms, account deletion.
**V1.5:** origin, destination, SoC inputs, results, alternatives, stops, stop detail, saved journeys.
**V2:** payment methods, confirm, active session, summary, receipt, refunds.

Home shows brand, location, active vehicle, map with clustered markers, and a draggable list with distance, compatibility, kW, tariff, availability and freshness. Details also show operator, address, hours, connector counts, source and recent reports.

**States on every data screen:** loading, skeleton, empty, error, offline, permission denied, retrying, success, partial.
**Performance:** target 4–6 GB devices; isolate map rebuilds; cluster, paginate, debounce, cache.

**Admin:** metrics from real data only (users, stations, verified, operators, connectors, freshness, sync health, pending reports, failures, pilot density); station CRUD and merge queue; vehicle approval; operator and sync monitor (secrets hidden); moderation with evidence, duplicates and suspensions; audit log.

## 9. Security, privacy, compliance
- OTP behind `OtpDeliveryAdapter`; salted hash or HMAC; 5 min expiry; 5 attempts; resend cooldown; per-phone and per-IP limits. E.164, default +91. Guest browsing allowed; login to save, report, sync.
- **Production must refuse to boot if `OTP_PROVIDER=sandbox`.**
- Short-lived access tokens; rotating hashed refresh tokens with reuse detection; device management; real account erasure.
- TLS, encrypted credentials, parameterized SQL, CSP/XSS/CSRF protection, upload type/size checks with EXIF stripping, dependency and secret scans, immutable audit logs, no secrets or PII in logs.
- Foreground location only, manual search fallback, no background tracking, defined retention.
- Compliance checklist: DPDP, consumer e-commerce rules, Play Store data and deletion policies, Ministry of Power EV guidelines, retention, terms, privacy notice; RBI PA rules and GST for V2. Controls are not legal compliance.

## 10. Route planning, AI, payments
- **Routes (V1.5):** vehicle, usable kWh, start and arrival SoC, Wh/km, distance, elevation, weather/traffic if reliable, charger power, compatibility, tariffs, freshness. Output stops, energy, time, cost, alternatives, all labelled estimates.
- **AI (V1.5+):** search intent, triage, report classification, anomaly detection, behind a provider adapter, grounded in backend data. Never invent availability, price or compatibility.
- **Payments (V2):** evaluate Razorpay/Cashfree eligibility, UPI, settlement and RBI PA rules; a gateway alone does not authorize collecting for CPOs. Order: capability check → operator authorization → idempotent payment → signed webhook → session monitoring → reconcile → receipt. States: `PENDING`, `AUTHORIZED`, `ACTIVE`, `COMPLETED`, `FAILED`, `CANCELLED`, `REFUND_PENDING`. Never trust client success screens.

## 11. Phases (run in this order)

| Phase | Deliverables | Read | Extra skills | Gate |
|---|---|---|---|---|
| **0 Foundation** | Audit Git, Node, pnpm, Docker, Flutter, Android SDK, emulator; create STATE, TASKS, AGENTS, ROADMAP, BLOCKERS, system design, risks, dependencies, setup guide | §4, §12 | source-driven-development, readme | Audit complete, gaps logged |
| **1 Research, PRD** | competitor-analysis, market-opportunity, mvp-prd | §2, §3 | source-driven-development | Cited, nothing invented |
| **2 Design system** | brand candidates, brand-config with Dart and TS tokens, wireframes | §3, §8 | ui-ux-pro-max, taste-skill, frontend-design | Tokens build |
| **3 Bootstrap** | monorepo, Compose, CI, env example, maps evaluation, SECURITY, CHANGELOG, README | §4 | contract-first, insecure-defaults, supply-chain-risk-auditor, readme | Services healthy; all apps build |
| **4 Backend** | V1 migrations, auth, RBAC, vehicles, operators, stations, OpenAPI, seeds | §5–§7, §9 | contract-first, attacking-jwt, testing-apis, insecure-defaults | Migrations up/down; auth tests; boot guard test |
| **5 Mobile base** | theme, navigation, auth, guest mode, profile, garage | §8, §9 | ui-ux-pro-max, taste-skill, testing-mobile-applications | `flutter analyze` clean; tests; debug APK |
| **6 Discovery** | geo search, filters, map, details, tariffs, freshness, saved, dedup | §5, §6, §8 | ui-ux-pro-max, testing-apis | `EXPLAIN ANALYZE` shows GiST; 10k rows p95 <300 ms |
| **7 Compatibility** | engine, API, badges, explanations | §6 | contract-first, differential-review | 100% branch coverage |
| **8 Community** | reports, evidence, duplicates, freshness decay, indicators | §6, §9 | testing-web-applications, testing-apis, differential-review | Upload and moderation API tests |
| **9 Integrations** | CPO onboarding doc, adapters, OCPI sandbox, sync, health | §6 | contract-first, source-driven-development, exploiting-ssrf | Contract, retry, rate-limit, dedup tests |
| **10 Admin** | console in §8 | §7, §8 | react-best-practices, composition-patterns, web-design-guidelines, tailwind-patterns, webapp-testing | Non-admin gets 403 on all admin routes; report flow E2E |
| **11 Hardening** | security, privacy checklist, load, resilience, backup/restore | §9, §12 | static-analysis, semgrep-rule-creator, variant-analysis, fp-check, supply-chain-risk-auditor, bug-reaper, threat-mitigation-mapping, mock-hunter, reporting-security-findings | No open critical/high; journeys 1–3 pass; restore verified |
| **12 Beta** | signed AAB/APK, privacy, terms, Play Data Safety, crash monitoring, pilot feedback | §9, §13 | testing-mobile-applications, web-design-guidelines | Reproducible release build; §13 met |
| **13 V1.5 routes** | route API and screens, notifications, analytics | §8, §10 | contract-first, ui-ux-pro-max, testing-apis | Journey 4 and energy tests pass |
| **14 V2 payments** | blueprints, interfaces, webhook check, state machine; live only with authorized credentials | §10 | contract-first, attacking-oauth-oidc (if used), testing-apis, differential-review | Signature and state tests; journey 5 only in authorized sandbox |
| **15 Launch** | site, pitch deck, business model, unit economics, budget, partner proposals, demo, support, pricing tests | §14 | frontend-design, taste-skill, pptx-official, readme | Projections labelled; no invented traction |

## 12. Process and testing
- Task fields: ID, phase, tier, description, priority, dependencies, module, acceptance criteria, tests, status (`NOT_STARTED`, `IN_PROGRESS`, `BLOCKED`, `IN_REVIEW`, `TESTING`, `COMPLETED`).
- Docs under `documentation/`: prd, architecture, api, database, integrations, security, testing, deployment, research, startup, decisions (ADRs), changelog.
- Unit, integration (real PostGIS and Redis) and E2E tests. **Journeys:** (1) OTP → vehicle → compatible charger → navigate; (2) location denied → search → filter → save; (3) report → admin approval → station updated; (4) route plan; (5) sandbox session and payment.
- Resilience: small/large screens, low memory, 3G, offline, GPS off, permission denied, backgrounding, process death, battery saver. Cached API p95 <500 ms.
- Environments: local, test, staging, production, separate secrets. CI lints, scans, tests and builds everything; production release is manual. Monitor latency, errors, DB, queues, sync, freshness, OTP abuse, crashes.

**Report after every phase:** gate status; completed work; commands and pass/fail/skip counts; skills used and missing; blockers; files, migrations and docs changed; next phase scope.

## 13. V1 release criteria
- Android journeys 1–3, all UI states, analyze and tests pass; APK and AAB build.
- Migrations reversible; auth and RBAC tested; geo index verified; compatibility fully covered.
- Every station traceable; no unsafe merges; unknowns stay unknown.
- No exposed secrets, plaintext OTPs or background tracking.
- Docs, support process, demo and pilot plan ready.

## 14. Business (Phase 15)
Core discovery stays free. Hypotheses: session commission, operator partnerships, premium routing and analytics, labelled sponsorships, charger referrals, fleet, OEM, white-label. Partner proposals (CPOs, aggregators, OEMs, fleets, RWAs, hotels, highway venues) define offer, data needed, integration, commercials, duties, security, SLA, termination.

---
**START:** Execute Phase 0 only. Make no destructive changes. Report, then stop and wait for approval.
