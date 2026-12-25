# Dependencies & Official Source Register — `[BRAND_NAME]`

> **Phase 0 status:** No application packages have been installed yet (`package.json`, `pubspec.yaml`, and lockfiles are created in Phases 3–5).  
> **Rule (`SPEC.md` §4 & `source-driven-development`):** Before installing any dependency in Phases 3–5, verify its **latest compatible version, maintenance activity, security advisories, and licence** against the official registry and documentation. Unchecked fields below are explicitly marked `[Verify at install]`.

## 1. Runtime & Toolchain Foundations

| Component | Target in `SPEC.md` | Local Host Status (2026-12-25) | Official Documentation |
|---|---|---|---|
| **Git** | Standard VCS | `2.53.0` (Installed) | `https://git-scm.com/doc` |
| **Node.js** | Node LTS | `v24.22.3` (nvm; Maintenance LTS until 2028-04-30), `v20.20.2` (nvm), `/usr/bin/node v24.24.0`. Node 26 (`Lithium`) is Active LTS since 2026-10-28 | `https://github.com/nodejs/release` |
| **pnpm** | Monorepo package manager | **MISSING** (`corepack 0.36.0` present) — `BLK-001` | `https://pnpm.io/installation` |
| **Docker & Compose** | Local infra & CI | Docker `28.5.2+dfsg4`, Compose plugin `v5.5.0` | `https://docs.docker.com/compose/` |
| **PostgreSQL + PostGIS** | PostgreSQL 16 + PostGIS (`GEOGRAPHY(Point,4326)`) | Containerized target: `postgis/postgis:16-3.5-alpine` (pin digest at Phase 3) | `https://hub.docker.com/r/postgis/postgis` |
| **Redis** | Cache, rate limits, BullMQ | Containerized target (pin Redis 7/8 alpine tag at Phase 3) | `https://redis.io/docs/` |
| **S3-Compatible Storage** | Report evidence objects | Containerized target (e.g., RustFS or MinIO-compatible; check licence at Phase 3) | `[Verify at Phase 3]` |
| **Flutter SDK** | Flutter stable | **MISSING** — `BLK-002` | `https://docs.flutter.dev/get-started/install/linux` |
| **JDK (Android builds)** | Java 17 minimum / Java 21 supported | OpenJDK `21.0.13.1` installed; default is `25.0.5.1`; `JAVA_HOME` unset — `BLK-003` | `https://docs.flutter.dev/platform-integration/android/setup` |
| **Android SDK** | Platform tools, build tools, platforms | `~/.android/sdk` has `cmdline-tools 19.0`, `platform-tools 37.0.1`, `build-tools 35.0.0/36.0.0`, `platforms android-36/37.0`, `ndk 27.0.12077973`, `cmake 3.22.1`; `emulator` missing — `BLK-003`, `BLK-004` | `https://developer.android.com/studio#command-tools` |

## 2. Planned Backend & Shared Packages (`apps/api`, `packages/*`) — Install in Phases 3–4

| Package / Tool | Purpose | Licence / Security / Maint. | Official Source |
|---|---|---|---|
| **TypeScript (strict)** | Language for API, Admin, shared packages | `[Verify version & licence at Phase 3]` | `https://www.typescriptlang.org/docs/` |
| **NestJS** | Modular monolith REST `/api/v1` framework | `[Verify at Phase 3]` | `https://docs.nestjs.com/` |
| **OpenAPI / Swagger (`@nestjs/swagger`)** | API docs & export to `packages/shared-types` | `[Verify at Phase 3]` | `https://docs.nestjs.com/openapi/introduction` |
| **ORM: Drizzle ORM OR TypeORM** *(pick one — see `ADR-0001`)* | PostgreSQL/PostGIS access + reversible SQL migrations | `[Verify at Phase 3/4]` — Drizzle official PostGIS guide verified | `https://orm.drizzle.team/docs/guides/postgis-geometry-point` / `https://typeorm.io/` |
| **BullMQ** | Redis-backed sync, freshness, dedup, health queues | `[Verify at Phase 3/9]` | `https://docs.bullmq.io/` |
| **Pino (`nestjs-pino`)** | Structured redacted JSON logging | `[Verify at Phase 3/4]` | `https://getpino.io/` |
| **JWT / Crypto libs** | Short-lived access tokens, rotating hashed refresh tokens | `[Verify maintained libs at Phase 4]` | `[Verify at Phase 4]` |
| **DTO validation (e.g., Zod or class-validator)** | Strict request/response validation | `[Verify at Phase 3/4]` | `[Verify at Phase 3/4]` |
| **Image sanitization (`sharp` or equivalent)** | Upload decoding/re-encoding & EXIF stripping | `[Verify native deps & licence at Phase 8]` | `[Verify at Phase 8]` |
| **OCPI 2.2.1 Protocol Spec** | Reference spec for `src/integrations/ocpi/v221/` (not an npm dep) | EVRoaming Foundation open spec | `https://evroaming.org/ocpi-background/` |

## 3. Planned Admin Packages (`apps/admin`) — Install in Phases 3 & 10

| Package / Tool | Purpose | Licence / Security / Maint. | Official Source |
|---|---|---|---|
| **Next.js (App Router)** | Admin web console | `[Verify at Phase 3]` | `https://nextjs.org/docs` |
| **Tailwind CSS** | Utility styling with `brand-config` tokens | `[Verify at Phase 3]` | `https://tailwindcss.com/docs` |
| **shadcn/ui / Radix UI** | Accessible UI primitives | `[Verify at Phase 3/10]` | `https://ui.shadcn.com/docs` / `https://www.radix-ui.com/` |
| **TanStack Query** | Server state caching & mutations | `[Verify at Phase 3/10]` | `https://tanstack.com/query/latest` |
| **React Hook Form + Zod** | Admin forms & schema validation | `[Verify at Phase 3/10]` | `https://react-hook-form.com/` / `https://zod.dev/` |

## 4. Planned Mobile Packages (`apps/mobile`, Flutter) — Install in Phase 5

| Package / Tool | Purpose | Licence / Security / Maint. | Official Source |
|---|---|---|---|
| **Material 3** | Built-in Flutter design system | Bundled with Flutter SDK | `https://docs.flutter.dev/ui/design/material` |
| **Riverpod (`flutter_riverpod`)** | State management & DI | `[Verify pub.dev version & licence at Phase 5]` | `https://riverpod.dev/` |
| **GoRouter (`go_router`)** | Declarative routing & auth/guest guards | `[Verify at Phase 5]` | `https://pub.dev/packages/go_router` |
| **Dio (`dio`)** | HTTP client (`X-Request-Id`, retry, refresh interceptor) | `[Verify at Phase 5]` | `https://pub.dev/packages/dio` |
| **Freezed (`freezed`)** | Immutable models & union states | `[Verify at Phase 5]` | `https://pub.dev/packages/freezed` |
| **`flutter_secure_storage`** | Encrypted token storage (Keystore/Keychain) | `[Verify at Phase 5]` | `https://pub.dev/packages/flutter_secure_storage` |
| **Local cache** | Offline station/garage caching | `[Evaluate Hive/Drift/SQLite at Phase 5]` | `[Verify at Phase 5]` |
| **Map adapter SDK** | Google Maps / Mappls / OSM (`flutter_map`) | **Deferred to Phase 3 Maps evaluation** | `[Evaluate in Phase 3]` |
| **FCM (`firebase_messaging`)** | Push notifications (V1.5 only) | `[Verify at Phase 13]` | `https://firebase.google.com/docs/cloud-messaging` |

## 5. Supply-Chain Checks Required Before Every Install (`SPEC.md` §4 & §11)
1. Confirm official repository, recent release activity, open CVEs, and compatible OSS licence (watch GPL/AGPL implications for commercial mobile/SaaS distribution).
2. Commit lockfiles (`pnpm-lock.yaml`, `pubspec.lock`) and run audit/vulnerability scans in CI (`pnpm audit`, secret scanner, dependency review).
3. Pin container image tags (and digests in staging/prod) rather than `:latest`.
