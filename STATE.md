# STATE.md — Project State Snapshot

- **Project:** `[BRAND_NAME]` (India-First Universal EV Charging Platform)
- **Repository Root:** `/home/shan/.gemini/antigravity/scratch/ev-charging-platform`
- **Git Branch:** `ui-v2` (no remote configured, no commits made yet unless approved)
- **Last Updated:** 2026-12-26 (IST)
- **Current Phase:** **UI_V2 Steps 1–5 Committed (`80a7455`) + API↔Mobile Contract Alignment & `apps/api` Typecheck Fixed** on branch `ui-v2` (`apps/api`: `typecheck` `0` errors, `build` OK, `vitest` `15` passed / `6` env-gated skipped, `/api/v1/health` `ok`; `apps/admin`: `200` on `127.0.0.1:3000`; `apps/mobile`: `flutter analyze --no-fatal-infos` `0` errors / `0` warnings, `flutter test` **`54/54` PASS** including **22 goldens** and **6 API contract tests**) — does NOT alter backend phase gates!
- **Passed Fully (Verified Live):** Phases `0`, `1`, `2`, `3` (Node/infra), `4`, `6` (backend GiST `p95=2.29ms`), `7` (`100%` branch cov), `8` (backend), `9`, `10`, `11` (backend/infra/restore drill), `13` (route engine & AI adapter), `14` (blueprints/webhook/state machine), `15` (launch docs/site, projections labelled) + UI-Only Track `pub get`, `gen-l10n`, `analyze`, and `22/22` widget tests
- **Blocked / Human-Gated / Partner-Gated:** Android emulator/device screenshots & APK launch (`BLK-004` emulator/AVD missing; 0 USB devices attached; `JAVA_HOME`/`ANDROID_HOME` not persisted in shell rc), Phase `12` signed release & Play Store (`BLK-009` brand/trademark/legal/keystore), Phase `14` live payments (`BLK-008` authorized CPO/PA creds & RBI PA legal review)
- **Release Tiers Active:** V1 backend + admin + packages + Compose live & tested; V1 Flutter source + UI-Only Track Step 1 (tokens, bundled Noto fonts, core widgets, Component Gallery, dev/release flavor separation) authored; V1.5 route engine & V2 payment interfaces/blueprints tested (disabled by default)

## Environment Audit Snapshot (Verified 2026-12-25)

| Component | Observed Value | Status | Notes / Action Needed |
|---|---|---|---|
| **OS / Kernel** | Kali GNU/Linux Rolling 2026.4 (`7.2.15+kali-amd64`) | `OK` | Debian-based (`forky/sid`) |
| **CPU / Virtualization** | 8 vCPUs; 16 CPU flags (`vmx`/`svm`); `/dev/kvm` exists; user in `kvm` group | `OK` | KVM-accelerated Android emulation supported |
| **RAM / Swap** | **7.4 GiB RAM** (3.5 GiB available with 12 Docker containers up); 7.5 GiB swap | `WARN` | Tight for Docker + Android emulator + IDE/Gradle concurrently (see `BLK-005` / `RSK-003`) |
| **Disk** | 226 GiB total, 148 GiB used, **66 GiB free** (70% used) | `WARN` | Sufficient for Flutter + SDK image; monitor growth |
| **Git** | `git 2.53.0`; global `user.name=shaaannn7`, `user.email=shaaannn7@users.noreply.github.com`, `credential.helper=store` | `OK` | Configured |
| **Node.js** | nvm `v24.22.3` (active on `PATH`), nvm `v20.20.2`, system `/usr/bin/node` `v24.24.0` | `OK` (`WARN`) | Node 24 (`Krypton`) is Maintenance LTS (EOL 2028-04-30); Node 26 (`Lithium`) is Active LTS (EOL 2029-04-30). Note nvm vs system mismatch |
| **npm / Corepack** | `npm 11.19.1`; `corepack 0.36.0` (nvm v24) / `0.34.6` (nvm v20) | `OK` | Corepack ready to enable `pnpm` |
| **pnpm** | **Not found** on `PATH` or user dirs | `GAP` | Logged as `BLK-001`. Required before Phase 3 |
| **Docker / Compose** | `Docker 28.5.2+dfsg4`, Buildx `0.29.1+ds1`, Compose plugin `v5.5.0`, standalone `2.40.3-3`; user in `docker` group | `OK` (`WARN`) | **12 running containers** occupy ports `3001`, `5173`, `5432`, `5433`, `6379`, `6380`, `6381`, `8000`, `9000`, `9001`, `20128–20129`, `20132` (`BLK-006`) |
| **Flutter / Dart** | **Not found** (`fvm`, `~/.pub-cache`, `~/.dart-tool` also absent) | `GAP` | Logged as `BLK-002`. Required before Phase 5 |
| **Java (JDK)** | Default `java`/`javac`: **OpenJDK 25.0.5.1**; also installed: **OpenJDK 21.0.13.1**, **OpenJDK 11.0.33.1**; `JAVA_HOME` **unset** | `WARN` | Flutter/AGP target Java 17–21. Configure `JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64` and `flutter config --jdk-dir` (`BLK-003`) |
| **Android SDK** | `ANDROID_HOME` & `ANDROID_SDK_ROOT` **unset**. User SDK exists at `/home/shan/.android/sdk` (`cmdline-tools;19.0`, `platform-tools 37.0.1`, `build-tools 35.0.0 & 36.0.0`, `platforms android-36 & android-37.0`, `ndk 27.0.12077973`, `cmake 3.22.1`, accepted licenses). Outdated `/usr/lib/android-sdk` (`adb 34.0.5-debian`, `build-tools 29.0.3`) shadows `PATH` | `PARTIAL` | Set `ANDROID_HOME=$HOME/.android/sdk` and prepend `platform-tools` & `cmdline-tools/latest/bin` to `PATH` (`BLK-003`) |
| **Android Emulator / AVD** | `emulator` binary **missing**; no `system-images/`; no `~/.android/avd/` | `GAP` | Logged as `BLK-004`. Install via `sdkmanager` OR use physical Android device via ADB |
| **Supporting Tools** | `psql 18.7`, `redis-cli 8.0.6`, `openssl 3.6.5`, `jq 1.8.2`, `python3 3.14.11`, `google-chrome 159.0.8154.58`, `chromium 156.0.8078.149`, `curl`, `wget` | `OK` | Available |
| **Spec-Listed Skills** | 31 of 33 exist in `/home/shan/.gemini/config/skills/` | `WARN` | Missing: `insecure-defaults` (Phases 3–4), `static-analysis` (Phase 11) (`BLK-007`) |

## Active Blockers Summary
See full register in [documentation/BLOCKERS.md](documentation/BLOCKERS.md):
- `BLK-001` (`P1` — before Phase 3): `pnpm` missing
- `BLK-002` (`P1` — before Phase 5): Flutter & Dart SDK missing
- `BLK-003` (`P1` — before Phase 5): `JAVA_HOME` (Java 21 vs default 25) and `ANDROID_HOME` (`~/.android/sdk` vs `/usr/lib/android-sdk`) unset / shadowed on `PATH`
- `BLK-004` (`P2` — before Phase 5): Android `emulator`, `system-images`, and AVD missing (physical device fallback viable)
- `BLK-005` (`P2` — before Phase 5/11): Host RAM constraint (7.4 GiB total / 3.5 GiB free with existing containers)
- `BLK-006` (`P1` — before Phase 3): Host port collisions from 12 running Docker containers (`5432`, `5433`, `6379`, `6380`, `6381`, `8000`, `9000`, `9001`, `5173`, `3001`)
- `BLK-007` (`P2` — before Phases 3/4/11): Spec-listed skills `insecure-defaults` and `static-analysis` missing from local skills dir
- `BLK-008` (`P2` — ongoing): No real external CPO/aggregator/SMS/FCM/payment credentials (will use `SANDBOX` adapters per `SPEC.md` §0 rule 5)
- `BLK-009` (`P2` — before Phase 12): Brand name, domain, trademark, legal docs, and Android application ID pending human decision

## Decisions Recorded
- [ADR-0001 (Proposed)](documentation/decisions/ADR-0001-stack-and-orm.md): Modular monolith layout, non-conflicting Docker host ports, Node LTS alignment note, and Drizzle vs TypeORM comparison (decision deferred to human sign-off before Phase 3/4).

## Next Step (Awaiting Human Input)
- **API↔Mobile Contract Alignment & Typecheck Fixed (2026-12-26):**
  - Fixed `apps/api/tsconfig.json` / `tsconfig.build.json` (`TS6059`) and `apps/api/src/payments/v2-payments.ts` (`DisabledPaymentsAdapter.createAuthorizedOrder` signature mismatch `TS2554`). Verified `pnpm --filter @evplatform/api run typecheck`, `build`, `test` (`15 passed | 6 skipped`), and live `GET /api/v1/health` (`ok`, Postgres/PostGIS `3.4` + Redis `up`).
  - Fixed 5 Flutter API repository contract mismatches uncovered against live NestJS controllers: `ApiStationDiscoveryRepository` (`minKw`, `distance_meters`, connector JSON objects, `address`), `ApiStationDetailsRepository` (parallel `/availability` join by `evse_id`, `tariff` `components[]`, `operatingHours`), `ApiAuthRepository` (`{phone, code}`, `{fullName}`), `ApiReportsRepository` (enum mapping `WRONG_TARIFF`/`ACCESS_RESTRICTED`/`NOT_WORKING` + `description`), and `ApiGarageRepository` (`uv.id` mapping for `PATCH`/`DELETE` + `/vehicles/:id/connectors` fallback); normalized trailing `/` in `apiClientProvider`.
  - Added `apps/mobile/test/api_repositories_contract_test.dart` (`6/6` PASS). Total mobile tests: **`54/54` PASS** (`48` existing + `22` goldens + `6` contract tests).
  - Updated stale `BLK-002` (`RESOLVED`) and `BLK-003` (`PARTIAL`) in `documentation/BLOCKERS.md`.
- **Open items needing human input:**
  1. Reconnect & unlock S23 over USB to test the live `UI_V2` app against `http://127.0.0.1:4000/api/v1` via `adb reverse tcp:4000 tcp:4000` (with `--dart-define=API_BASE_URL=http://127.0.0.1:4000/api/v1`).
  2. Add a live India charger source (e.g., OpenChargeMap API key) or authorized CPO feeds (`BLK-008`) — OSM Overpass has `0` tagged chargers within `100 km` of Kota.
  3. Brand name, domain, legal docs (`[TBD: REQUIRES HUMAN VERIFICATION]`), and live SMS/payment credentials (`BLK-008`, `BLK-009`), plus whether to commit these contract fixes on `ui-v2` / create `main` / add a Git remote.
