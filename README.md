# `[BRAND_NAME]` — India-First Universal EV Charging Platform

One Android-first app to find, compare, and navigate to EV chargers across networks, matched to the user's exact vehicle (`2W`, `3W`, `4W`). Built around compatibility accuracy, provenance/freshness transparency, swappable providers and maps, and strict security defaults.

> **Current Status — Phase 0: Foundation (`PASS`, awaiting human approval)**  
> This repository currently contains the specification, environment audit, governance docs, baseline architecture, risk/blocker registers, and local setup guide. **No application code, Docker Compose files, or database migrations exist yet** — those begin in Phases 3–4 after human approval.  
> Brand name `[BRAND_NAME]` and Android application ID are placeholders until approved (`packages/brand-config`, starting in Phase 2).

## Key Principles & Planned Capabilities
- **Compatibility first:** Never recommend an incompatible charger; never display `UNKNOWN` as `AVAILABLE`.
- **Provenance & freshness:** Station, spec, and tariff records carry `source_type`, `source_name`, `verified_at`, and `freshness_status`. Development seeds are tagged `DEV_SEED_UNVERIFIED`.
- **Swappable adapters:** CPO/OCPI 2.2.1 (`SANDBOX` mock in V1), OTP delivery (`sandbox` blocked in production), maps/geocoding (Google vs Mappls vs OSM evaluated in Phase 3), S3-compatible storage, AI (V1.5+), and payments (V2, partner-gated).
- **Release tiers:**
  - **V1:** Auth, profile, garage, vehicle/connector catalog, compatibility engine (`100%` branch coverage), canonical charger DB, discovery, details, tariffs, saved stations, community reports, support tickets, admin console, sandbox OCPI 2.2.1.
  - **V1.5:** Route planning (labelled estimates), FCM notifications, analytics, grounded AI helpers.
  - **V2 (partner-gated):** Sessions, payments, refunds, receipts, settlements.

## Planned Tech Stack (`SPEC.md` §4)
- **Monorepo:** `pnpm` workspaces, modular monolith (no microservices)
- **Mobile (`apps/mobile`, Phase 5+):** Flutter stable, Material 3, Riverpod, GoRouter, Dio, Freezed, `flutter_secure_storage`, local cache, map adapter, FCM (V1.5)
- **API (`apps/api`, Phase 3–4+):** Node LTS, strict TypeScript, NestJS, REST `/api/v1`, OpenAPI, PostgreSQL 16 + PostGIS (`GEOGRAPHY(Point,4326)` + GiST), Drizzle ORM or TypeORM (`ADR-0001`), Redis, BullMQ, JWT, RBAC, Pino
- **Admin (`apps/admin`, Phase 3 & 10+):** Next.js App Router, Tailwind CSS, shadcn/Radix, TanStack Query, React Hook Form, Zod
- **Shared Packages (`packages/*`):** `brand-config`, `shared-types`, `compatibility`
- **Infra (`infra/*`, Phase 3+):** Docker Compose (non-conflicting ports), GitHub Actions, S3-compatible storage, encrypted backups

## Prerequisites & Local Environment Audit (2026-12-25)

| Requirement | Audited Status on This Host | Action |
|---|---|---|
| Git | `2.53.0` (`OK`) | None |
| Node.js | nvm `v24.22.3` (`OK` / Maintenance LTS); Node 26 is Active LTS | Decide `.nvmrc` pin (`BLK-010`) |
| `pnpm` | **Missing** (`corepack 0.36.0` available) | Enable before Phase 3 ([setup-guide.md §2](documentation/deployment/setup-guide.md#2-enable-pnpm-via-corepack-unblocks-blk-001--phase-3)) |
| Docker / Compose | `28.5.2` / `v5.5.0` (`OK`, 12 other containers running) | Use non-conflicting host ports in Phase 3 (`BLK-006`) |
| Flutter & Dart | **Missing** | Install before Phase 5 ([setup-guide.md §3](documentation/deployment/setup-guide.md#3-install-flutter-stable-sdk-unblocks-blk-002--phase-5)) |
| JDK & Android SDK | OpenJDK `21` + `~/.android/sdk` present; env vars unset; default JDK is `25` | Configure env before Phase 5 ([setup-guide.md §4](documentation/deployment/setup-guide.md#4-configure-jdk-21--user-android-sdk-unblocks-blk-003--phase-5)) |
| Android Emulator | **Missing** (`/dev/kvm` available; 7.4 GiB RAM tight) | Prefer physical USB device or add modest AVD ([setup-guide.md §5](documentation/deployment/setup-guide.md#5-android-testing-target-physical-device-vs-emulator-blk-004--blk-005)) |

Full step-by-step instructions, verification commands, and troubleshooting live in [documentation/deployment/setup-guide.md](documentation/deployment/setup-guide.md).

## Current Repository Structure (Phase 0)

```text
ev-charging-platform/
├── SPEC.md                                 # Verbatim source specification
├── AGENTS.md                               # Session rules, non-negotiables, verified skill matrix
├── STATE.md                                # Current phase, env audit snapshot, blockers summary
├── TASKS.md                                # Ordered backlog (SPEC.md §12 fields)
├── ROADMAP.md                              # Phases 0–15 roadmap & dependency diagram
├── README.md                               # This file
├── .gitignore                              # Secrets, builds, dumps, caches
└── documentation/
    ├── README.md                           # Index of all §12 documentation folders
    ├── BLOCKERS.md                         # Environment, external API & human-gate blockers
    ├── architecture/
    │   ├── system-design.md                # Modular monolith design, adapters, ports, targets
    │   ├── risks.md                        # Risk register (technical, data, security, legal, HW)
    │   └── dependencies.md                 # Official source & supply-chain register
    ├── deployment/
    │   └── setup-guide.md                  # Kali Linux dev setup guide
    ├── decisions/
    │   └── ADR-0001-stack-and-orm.md       # PROPOSED: Drizzle vs TypeORM, Node LTS, ports
    ├── changelog/
    │   └── CHANGELOG.md                    # Phase-by-phase changelog
    └── {prd,api,database,integrations,security,testing,research,startup}/
```

## Available Scripts
None yet — workspace scripts (`pnpm lint`, `pnpm typecheck`, `pnpm test`, `pnpm build`, `flutter analyze`, `flutter test`) will be added in **Phase 3 (Bootstrap)** and **Phase 5 (Mobile Base)**.

## Testing & Verification Status
Phase 0 delivers documentation and a read-only environment audit; automated test suites begin in Phase 3/4. Planned test tiers per `SPEC.md` §12:
- Unit tests (including **100% branch coverage** for `packages/compatibility` in Phase 7)
- Integration tests against real PostGIS and Redis containers
- E2E journeys 1–5 (OTP → garage → compatible charger → navigate; denied location → search/filter/save; report → admin approval; route plan [V1.5]; sandbox session/payment [V2])

## Key Links
- **Specification:** [SPEC.md](SPEC.md)
- **Current State:** [STATE.md](STATE.md)
- **Tasks:** [TASKS.md](TASKS.md)
- **Blockers:** [documentation/BLOCKERS.md](documentation/BLOCKERS.md)
- **System Design:** [documentation/architecture/system-design.md](documentation/architecture/system-design.md)
- **Risks:** [documentation/architecture/risks.md](documentation/architecture/risks.md)
- **Dependencies:** [documentation/architecture/dependencies.md](documentation/architecture/dependencies.md)
- **Setup Guide:** [documentation/deployment/setup-guide.md](documentation/deployment/setup-guide.md)
- **ADRs:** [documentation/decisions/ADR-0001-stack-and-orm.md](documentation/decisions/ADR-0001-stack-and-orm.md)
