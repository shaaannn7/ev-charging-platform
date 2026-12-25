# ROADMAP.md — Phased Delivery Roadmap (`[BRAND_NAME]`)

> **Rule (`SPEC.md` §0 rule 6):** Execute strictly **one phase at a time**. Pass each phase's exit gate, update `STATE.md` and `TASKS.md`, report, and **STOP for human approval**.

## Release Tiers
- **V1 (Phases 0–12):** Core discovery, vehicle compatibility, canonical charger DB, community verification, support, admin console, sandbox OCPI 2.2.1, security hardening, Android beta release.
- **V1.5 (Phase 13):** Route planning, notifications (FCM), analytics, grounded AI helpers (only after V1 is in beta).
- **V2 (Phase 14 — partner-gated):** Sessions, payments, refunds, receipts, settlements (interfaces & sandbox only until real authorized credentials exist).
- **Launch & GTM (Phase 15):** Site, pitch deck, business model, unit economics, budget, partner proposals, demo, support, pricing tests.
- **Human-gated items:** Legal, trademark, regulatory claims, and live partner credentials (`[TBD: REQUIRES HUMAN VERIFICATION]`).

## Phase Sequence

| Phase | Name | Tier | Core Deliverables | Read (`SPEC.md`) | Gate | Status |
|---|---|---|---|---|---|---|
| **0** | Foundation | V1 | Env audit, `SPEC.md`, `STATE.md`, `TASKS.md`, `AGENTS.md`, `ROADMAP.md`, `BLOCKERS.md`, system design, risks, dependencies, setup guide | §0–§2, §4, §12 | Audit complete, gaps logged | **PASS** |
| **1** | Research & PRD | V1 | `competitor-analysis.md` (11+ competitors + govt interoperability), `market-opportunity.md`, `mvp-prd.md` (Personas A–E + journeys) | §0–§2, §3 | Cited with dates; facts separated from assumptions; nothing invented | **PASS** |
| **2** | Design System | V1 | 20+ original brand candidates (`UNVERIFIED`), `packages/brand-config` with Dart & TS AMOLED tokens, wireframes | §0–§2, §3, §8 | Tokens build cleanly | **PASS** |
| **3** | Bootstrap | V1 | `pnpm` monorepo (`apps/*`, `packages/*`), Docker Compose (non-conflicting ports), CI workflows, `.env.example`, maps evaluation (Google/Mappls/OSM), `SECURITY.md`, `CHANGELOG.md`, `README.md` | §0–§2, §4 | Services healthy; all apps build | **PASS** (`apps/mobile` awaits `BLK-002`) |
| **4** | Backend | V1 | V1 reversible SQL migrations (PostGIS), OTP auth & JWT/refresh rotation, RBAC, vehicles, operators, stations, OpenAPI, `DEV_SEED_UNVERIFIED` seeds | §0–§2, §5–§7, §9 | Migrations up/down; auth tests; `OTP_PROVIDER=sandbox` production boot guard test | **PASS** (`9/9` real PostGIS+Redis tests) |
| **5** | Mobile Base | V1 | Flutter Material 3 AMOLED theme, GoRouter nav, Riverpod state, Dio client, OTP auth, guest mode, profile, garage | §0–§2, §8, §9 | `flutter analyze` clean; tests pass; debug APK builds | **`BLOCKED_ENV`** (source authored; `BLK-002`/`BLK-003`) |
| **6** | Discovery | V1 | PostGIS geo search, filters, clustered map, station details, tariffs, freshness, saved stations, dedup query/review | §0–§2, §5, §6, §8 | `EXPLAIN ANALYZE` shows GiST; 10k rows p95 `<300 ms` | **PASS (backend: GiST `p95=2.29ms`; mobile UI awaits `BLK-002`)** |
| **7** | Compatibility | V1 | Pure TS `packages/compatibility`, API endpoints, mobile badges & plain-language explanations | §0–§2, §6 | **100% branch coverage** | **PASS** (100% v8 Stmts/Branch/Funcs/Lines; API wired) |
| **8** | Community | V1 | Reports, evidence upload (type/size checks, EXIF strip), duplicate flags, freshness decay, qualitative reliability indicators | §0–§2, §6, §9 | Upload and moderation API tests pass | **PASS** (backend + EXIF stripper; mobile UI awaits `BLK-002`) |
| **9** | Integrations | V1 | CPO onboarding doc, `ChargingProviderAdapter`, OCPI 2.2.1 mock server & adapter (`versions`, `credentials`, `locations`, `tariffs`), BullMQ sync & health | §0–§2, §6 | Contract, retry, rate-limit, dedup tests pass | **PASS** (OCPI mock + SSRF guard + sync + dedup tests pass) |
| **10** | Admin Console | V1 | Next.js App Router admin: real-data metrics, station CRUD + merge queue, vehicle approval, operator/sync monitor (secrets hidden), moderation, audit log | §0–§2, §7, §8 | Non-admin gets `403` on all admin routes; report flow E2E passes | **PASS** (12/12 admin routes `401`/`403` + Journey 3 E2E + Admin build) |
| **11** | Hardening | V1 | Security review, privacy/compliance checklist, load tests, resilience tests, backup/restore drill | §0–§2, §9, §12 | No open critical/high; journeys 1–3 pass; restore verified | **PASS (backend/infra)** (`pnpm audit` 0 high/crit, restore `4|10|9` exact match; Android runtime awaits `BLK-002`) |
| **12** | Beta | V1 | Reproducible signed AAB/APK, privacy notice, terms, Play Data Safety draft, crash monitoring, pilot feedback loop | §0–§2, §9, §13 | Reproducible release build; all §13 V1 criteria met | **`BLOCKED_ENV` / `HUMAN_GATED`** (checklists drafted; needs `BLK-002`, `BLK-003`, `BLK-009`) |
| **13** | V1.5 Routes | V1.5 | Route planning engine (`isEstimate: true`), grounded AI adapter skeleton, V1.5 spec | §0–§2, §8, §10 | Journey 4 and energy estimation tests pass | **PASS (engine/tests; FCM & mobile screens gated on V1 beta + `BLK-002`/`BLK-008`)** |
| **14** | V2 Payments | V2 | Payment/session blueprints (`v2-payments-blueprint.sql`), interfaces, Razorpay/Cashfree/RBI PA evaluation, HMAC webhook check, state machine | §0–§2, §10 | Signature & state-machine tests pass; journey 5 only in authorized sandbox | **PASS (blueprints/interfaces/tests; live partner-gated on `BLK-008`)** |
| **15** | Launch | Launch | Static launch preview site, pitch deck outline, business model, unit economics, partner proposals, demo script, support process | §0–§2, §14 | Projections explicitly labelled; no invented traction | **PASS (`pptx` export pending brand approval `BLK-009`)** |

## Critical Path & Dependency Graph

```mermaid
flowchart LR
  P0["Phase 0: Foundation"] --> P1["Phase 1: Research & PRD"]
  P1 --> P2["Phase 2: Design System"]
  P2 --> P3["Phase 3: Bootstrap"]
  P3 --> P4["Phase 4: Backend Core"]
  P4 --> P5["Phase 5: Mobile Base"]
  P4 --> P6["Phase 6: Discovery"]
  P5 --> P6
  P4 --> P7["Phase 7: Compatibility"]
  P6 --> P8["Phase 8: Community"]
  P4 --> P9["Phase 9: Integrations"]
  P8 --> P10["Phase 10: Admin"]
  P9 --> P10
  P7 --> P11["Phase 11: Hardening"]
  P10 --> P11
  P11 --> P12["Phase 12: Beta (V1 Exit)"]
  P12 --> P13["Phase 13: V1.5 Routes"]
  P13 --> P14["Phase 14: V2 Payments"]
  P12 --> P15["Phase 15: Launch"]
```

## Pilot Rollout Hypotheses (Design for All India; Never Imply Coverage)
1. Jaipur
2. Kota
3. Jaipur–Kota corridor
4. Delhi NCR
5. Rest of Rajasthan
*(All marked as hypotheses until verified field/CPO data exists.)*
