# Changelog — `[BRAND_NAME]`

All notable changes to this project will be documented in this file. Format inspired by Keep a Changelog (`https://keepachangelog.com/`).

## [Unreleased] — Real-Time Foreground GPS & OpenStreetMap Overpass Chargers (2026-12-25)

*Discovery & location pass — does not change backend phase gates of `SPEC.md`.*

### Added / Changed
- **Foreground GPS (`core/services/device_location_service.dart`, `android/app/src/main/AndroidManifest.xml`):** Added `geolocator 14.2.0` (`ACCESS_FINE_LOCATION` + `ACCESS_COARSE_LOCATION` only — zero background tracking). Uses `LocationAccuracy.medium` with cached fused fallback for fast indoor locks, plus foreground stream (`distanceFilter: 30 m`) canceled cleanly on dispose.
- **Real nearby EV chargers (`features/discovery/data/osm_overpass_discovery_repository.dart`):** Queries OpenStreetMap Overpass API (`25 km` radius, exact Haversine km, nearest-first), parses real `socket:*`, `output`, `operator`, `opening_hours`, `fee`, and `access` tags, and serves real Station Details via `OsmOverpassDetailsRepository`. Strictly sets `availability: unknown` (`"Status unknown"`), `freshness: unverified`, `verdict: unknown`, and `pricePerKwhInr: null` (`"Price not available"`) when untagged. Wired single-shot Nominatim geocoding into **Set location**.
- **Map & UX polish (`core/widgets/maplibre_map_adapter.dart`, `discovery_controller.dart`, `home_screen.dart`):** Added `updateContentInsets` bottom camera padding so the emerald location beacon sits above the sheet rim, animated camera recenter on GPS fix, added `48 dp` `Recenter` button, and stopped flashing `permissionDenied` before GPS completes.
- **Unit test:** Added `test/osm_overpass_repository_test.dart` covering Haversine sorting, connector parsing, and honest unknown/unverified invariants.
- Verified: `flutter gen-l10n`, `flutter analyze --no-fatal-infos` (`0` errors / `0` warnings, `61` `material_ui` deprecation infos), `flutter test` (**`40/40` PASS**), `app-debug.apk` rebuilt (`44.9s`) and installed (`Success`) on local Android device (**`0` crashes**; phone asleep on AOD during final screencap). Note: OSM Overpass currently has `0` tagged EV chargers within `100 km` of the Kota region vs `25+` in Delhi NCR & Bengaluru.

## [Unreleased] — Real Dark Vector Maps & Mood-Inspired UI Polish (2026-12-25)

*UI & map-adapter pass — does not change backend phase gates of `SPEC.md`.*

### Added / Changed
- **Real dark vector maps (`core/widgets/maplibre_map_adapter.dart`, `android/app/build.gradle.kts`, `main_dev.dart`, `discovery_controller.dart`):** Added `maplibre_gl 0.28.1` (`minSdk = 24`) behind `MapProviderAdapter`, pointing to free zero-key **OpenFreeMap Dark** (`https://tiles.openfreemap.org/styles/dark`) with required `© OpenFreeMap · © OpenStreetMap` attribution, centered emerald location beacon, and logical-pixel `toScreenLocationBatch` callout sync. Release builds remain swappable via `--dart-define=MAP_STYLE_URL=...` (defaulting to offline `SandboxMapAdapter` when unset). Caught and rejected CARTO keyless tiles after visual inspection returned `"API KEY REQUIRED"`.
- **Mood-inspired visual polish (no copied art/names/V2 features):**
  - `StationMapMarker`: opaque pill callout with companion right-side shape-coded pin badge and emerald-tinted selected state.
  - `StationPreviewCard`: original vector charger bay tile, compact distance pill, icon-led kW & freshness rows, full-width pill `#8AE0A3` `Navigate` button (hides redundant subtitle when stacked at `200%` / `320 dp`).
  - `VehicleSilhouette` / `VehicleDetailScreen`: concentric emerald floor rings beneath original 2W/3W/4W silhouettes + 2-column AC/DC metric tiles + pill actions (zero fake battery/range/lock telemetry).
  - `StationDetailsScreen` / `station_detail_sections.dart`: borderless tonal sections, honest multi-segment connector status strip (live green, stale amber, unknown dark), pill `#8AE0A3` `Navigate` button.
  - `SandboxMapAdapter`: upgraded placeholder grid to calm dark road-network vector canvas + center beacon so offline/golden views match live maps.
- Verified: `flutter analyze --no-fatal-infos` (`0` errors / `0` warnings, `61` `material_ui` deprecation infos), `flutter test` (**`39/39` PASS**: `25` widget + `14` goldens), live `app-debug.apk` (`140M`, `lib/main_dev.dart`) installed & launched on local Android device showing real Jaipur streets with **0 crashes** (`s23_maps_live.png`).

## [Unreleased] — 8-Repo Improvement & Hardening Pass (2026-12-25)

*Full audit in `documentation/testing/repo-improvements-audit.md` — does not change backend phase gates of `SPEC.md`.*

### Security & Binary Hardening (`strix`, `ImHex`, `reverse-skill`)
- **SSRF bypass fix (`apps/api/src/integrations/ssrf-guard.ts`):** Expanded IPv6 into 8×16-bit words and extracted embedded IPv4 from `::ffff:0:0/96`, `::/96`, NAT64 (`64:ff9b::/96`, `64:ff9b:1::/48`), and `2002::/16`; blocked `fe80::/10`, `192.0.0.0/24`, `198.18.0.0/15`, `224.0.0.0/4`, and unconditional metadata IPs (`[::ffff:a9fe:a9fe]` included). Fixed 7 PoC-verified bypasses.
- **Swagger gating (`apps/api/src/main.ts`):** Only mount `/api/docs` when `NODE_ENV !== 'production'`.
- **Admin security headers (`apps/admin/next.config.ts`):** Added `Content-Security-Policy`, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, and `Permissions-Policy`.
- **Photo binary stripping (`apps/api/src/community/exif-strip.ts`, `infra/security/ev_photo_upload.hexpat`):** Drop JPEG trailing bytes past `FF D9` (`EOI`), clear WebP `VP8X` `EXIF`/`XMP` flag bits (`0x08`/`0x04`), bound RIFF parsing, and enforce PNG `IHDR`/`IEND` ordering; added reusable ImHex `1.38.1` pattern file.
- **Android manifest hardening (`apps/mobile/android/app/src/main/AndroidManifest.xml`, `src/debug/AndroidManifest.xml`):** Following read-only `apktool d -s` triage (`0` hardcoded keys), set `android:allowBackup="false"` and `android:usesCleartextTraffic="false"` in main manifest with debug-only cleartext override.

### Web & Mobile Craft (`lenis`, `react-bits`, `animate-ui`, `emilkowalski/skills`, `unslop`)
- **`apps/admin`:** Installed `lenis` (`1.3.32`) and `motion` (`15.0.3`); wired `SmoothScrollProvider` (reduced-motion safe); live-fetched React Bits `CountUp.tsx` (pruned `AnimatedList.tsx` due to purple gradient/Hugeicons); added `animate-ui`-style `AnimatedNavTab` (`layoutId`) & `AnimatedSectionPanel`; executed full `unslop` pass (removed uppercase tracked label, tonal borderless cards, sentence-case headings, `aria-current="page"`, loading/error/empty states across all 8 tabs); added `--ease-out` / `scale(0.97)` press feedback and `prefers-reduced-motion`.
- **`apps/mobile`:** Confirmed `0` unslop issues in `app_en.arb`; added `EvMotionCurves` (`Cubic(0.23, 1, 0.32, 1)`) and reduced-motion-safe `_PressableScale` (`0.97`) on `PrimaryButton` / `SecondaryButton`; updated `ExpandableNavBar` curves.
- Verified: `apps/api` build + **`21/21` Vitest PASS**; `apps/admin` `tsc --noEmit` + `next build` OK; `apps/mobile` `flutter analyze` (`0` errors/`0` warnings) + **`39/39` PASS**.

## [Unreleased] — Home & Garage Restyle (2026-12-25)

*UI-only track — does not change backend phase gates of `SPEC.md`.*

### Added / Changed
- **Map callouts (`core/map_adapter.dart`, `core/widgets/station_marker.dart`):** Upgraded map markers into calm opaque AMOLED callout pills showing shape-coded fit/neutral icon + station name + tabular distance (`excludeSemantics: true` to prevent TalkBack double-reading), with `#8AE0A3` selected outline and clamped edge positioning.
- **Marker-tap preview card (`features/discovery/presentation/widgets/station_preview_card.dart`):** Docked borderless tonal card opened when tapping a map callout (name, close, compatibility badge only when EV selected, distance, max kW, availability + freshness, price / `"Price not available"`, `Navigate`, `Details`). Docked cleanly below the map in a `Column` so zero overlap occurs with pins or callouts at `100%` or `200%` text.
- **Softer cards & stronger hierarchy:** Borderless tonal `c.elevated` cards in `app_theme.dart`, `station_card.dart`, `garage_list_screen.dart`, `vehicle_detail_screen.dart`, and `account_screens.dart`; removed header/sheet hairline borders on Home; softened `InfoPill` and `CompatibilityBadge`; bold station/model names and prominent tabular prices.
- **Original EV silhouettes (`features/garage/presentation/widgets/vehicle_silhouette.dart`):** Minimal geometric `CustomPainter` side profiles for `2W`, `3W`, and `4W` (with `#8AE0A3` charge-port dot for primary EV) used in Garage cards and Vehicle details hero panel. Added fictional 3W `Metro Trike Cargo` fixture in `dev_step4_fixtures.dart`.
- **Opaque `ExpandableNavBar` (`core/widgets/expandable_nav_bar.dart`):** Replaced `NavigationBar` across Home, Garage, Saved, and Profile with a calm opaque AMOLED floating capsule (zero blur/glass/glow over map) featuring an expandable active-EV quick drawer and a compact `200%` / `320 dp` layout that expands only the selected tab label so nothing truncates to `Ex...`.
- Verified: `flutter gen-l10n`, `flutter analyze --no-fatal-infos` (`0` errors / `0` warnings, `60` `material_ui` deprecation infos), `flutter test` (**`39/39` PASS**: `25` widget + `14` golden PNGs visually inspected), release graph (`64` files, `0` dev-flavor imports), ARB audit (`307` keys, `0` unused).

## [Unreleased] — UI Fix Pass (Home, Station details, Add vehicle) (2026-12-25)

*UI-only track — does not change backend phase gates of `SPEC.md`.*

### Fixed (P0 / P1 / P2)
- **P0 #1:** No-vehicle state hides compatibility badges, vehicle-specific kW, and colored markers on Home, Search, Saved, Station details, and connector sheet; shows `"Station max X kW"` / `"Connector max X kW"` and neutral pins instead.
- **P0 #2:** `AvailabilityPill` always includes freshness/update time (`"Available · updated 2 min ago"`, `"Out of order · updated 5 min ago"`, `"Last reported available, 3 h ago"`, or warning `"update time unknown"` — never green without timestamp).
- **P0 #3:** Added connector `c3` (`AvailabilityKind.unknown`, `FreshnessKind.unverified`) confirming `"Status unknown"` displays explicitly.
- **P1 #4:** Compact 2-row Home chrome (single-line `SampleDataBanner`, single row for tappable location + vehicle chips, single row for `"Search"` + filter icon with badge + list/map toggle, deleted duplicate `"Search chargers"` button, capped scrollable chrome height).
- **P1 #5:** Station details sticky bottom bar stays on 1 row — full-width `Navigate` button with TalkBack-labelled `Save`/`Report` outlined icon buttons at `textScale >= 1.4` or `width < 360`.
- **P1 #6:** Computed `DraggableScrollableSheet` `minChildSize`/`initialChildSize`/`snapSizes` dynamically from pane height & `textScale` so `"4 nearby chargers"` never clips at `200%` / `320 dp`.
- **P2 #7–#11:** Station details header leads with large station name → operator → distance → address; removed redundant `"View breakdown"` when all rows are already inline (`isFee: true` renders `"Not available"`); fixed copy to `"Works only with your vehicle's portable charger on standard AC."`; replaced `"Manual area"` with tappable `"Set location"` sheet; map placeholder reads `"Map preview unavailable"` with coordinates/`"Configure provider"` gated behind `showDebugOverlay`.
- Repositioned dev flask FAB (`DevStateSwitcherFrame`) into open map pane space.
- Verified: `flutter gen-l10n`, `flutter analyze --no-fatal-infos` (`0` errors / `0` warnings, `57` `material_ui` deprecation infos), `flutter test` (**`32/32` PASS**: `23` widget + `9` golden PNGs), release graph (`59` files, `0` leaks).

## [Unreleased] — UI-Only Track Step 6: Polish, A11y & Release Isolation Audit (2026-12-25)

*UI-only track — does not change backend phase gates of `SPEC.md`.*

### Added / Changed
- Completed full static release-graph, localization, contrast, accessibility, and V1-scope audit in `documentation/testing/ui-step6-accessibility-audit.md`.
- Verified transitive release closure from `lib/main.dart`: **`59` local Dart files**, **`0` sample-data/dev-flavor leaks** (only `gallery/`, `flavors/dev/`, and `main_dev.dart` — `10` files — are unreachable from release).
- Extended `core/theme/app_theme.dart` with explicit `TextButtonThemeData` (`48 dp` min), `SwitchThemeData`, `CheckboxThemeData`, `RadioThemeData`, `DialogThemeData`, and `SnackBarThemeData`.
- Wired `sampleDataTooltip` via `Tooltip` in `SampleDataBanner`, added explicit `48 dp` `ConstrainedBox` on `_GarageVehicleCard`, and pruned `9` obsolete ARB keys (`0` unused keys).
- Re-verified `verify-tokens.mjs` (`keys=14, pairs=22, TS<->Dart parity OK`) and `@evplatform/brand-config` TypeScript build.

### Runtime Verification (2026-12-25 — Flutter `3.50.4` / Dart `3.14.4`)
- Installed official Flutter `3.50.4` Linux stable tarball into `~/development/flutter` (SHA-256 `42e2c5ae...abf468` verified `OK`).
- Fixed 1 compile error (`const ConnectorDetail` with string interpolation in `flavors/dev/dev_step2_fixtures.dart`), `use_build_context_synchronously` in `auth_screens.dart`, and `RadioGroup` migration in `intro_flow_screens.dart`.
- Fixed scroll/match assertions across 4 widget test files (`step1`, `step2`, `step3`, `step5`).
- `flutter pub get`: `79` packages resolved. `flutter gen-l10n`: passed. `flutter analyze --no-fatal-infos`: `0` errors, `0` warnings (`54` `material_ui` deprecation infos). `flutter test --reporter expanded`: **`22/22` passed**.

### Still Pending
- Golden PNG baselines, TalkBack manual walkthrough, and Android emulator/USB screenshots (`BLK-004`, 0 devices attached).

## [Unreleased] — UI-Only Track Step 5: Reports, Account & Support (2026-12-25)

*UI-only track — does not change backend phase gates of `SPEC.md`.*

### Added / Changed
- Built **Community Reports** (`features/reports/`): `ReportCategory`, `PhotoEvidencePicker` interface + `UnconfiguredPhotoEvidencePicker` (zero unverified plugin deps), `ReportsRepository`, `ApiReportsRepository` (`POST /chargers/:id/reports`, `GET /users/me/reports`), `SubmitReportScreen` (`/stations/:id/report`: category chips, note, photo evidence with EXIF/GPS-strip notice, confirmation view), `ReportHistoryScreen` (`/reports`: guest sync banner, photo tag, all 9 states). Wired `StationDetailsScreen` `Report` button to `/stations/:id/report`.
- Built **Account & Support** (`features/account/`): `AccountRepository`, `ApiAccountRepository` (`GET/POST /support/tickets`, `GET /users/me/export`, `DELETE /auth/account`, `POST /auth/logout`), `ProfileScreen` (bottom nav, reports/privacy/language/support/terms/delete/sign-out links), `PrivacyLocationScreen` (foreground-only toggle + data export), `TermsScreen` (`[TBD: REQUIRES HUMAN VERIFICATION]`, zero invented legal text), `DeleteAccountScreen` (checkbox + dialog confirmation), `SupportScreen` (ticket form + validation + history + all 9 states).
- Deleted legacy `features/screens/v1_screens.dart`. Every feature now lives cleanly under `features/<name>/{presentation,application,domain,data}`.
- Added dev-only `flavors/dev/dev_step5_fixtures.dart`, updated `dev_router.dart`, `main_dev.dart`, and release `core/routing/app_router.dart` (`0` `flavors/dev` imports).
- Expanded `app_en.arb` to `297` keys and added `test/step5_reports_account_test.dart`.
- Static verification passed across all `75` Dart files (entire release `lib/`: `0` `v1_screens` refs, `all l10n.*` valid, all imports resolved, `0` dev leaks, `0` hardcoded colors/dead callbacks/`₹0`/`flutter_gen`/`DEV_SEED_UNVERIFIED`/sandbox bypasses).

### Blocked
- `flutter gen-l10n`, `flutter analyze`, `flutter test`, golden tests, and screenshots **NOT run** (`BLK-002`–`BLK-004`).

## [Unreleased] — UI-Only Track Step 4: Onboarding, Auth & Garage (2026-12-25)

*UI-only track — does not change backend phase gates of `SPEC.md`.*

### Added / Changed
- Built **Onboarding** (`features/onboarding/presentation/intro_flow_screens.dart`): `SplashScreen` (`/splash`, timer-free accessible Continue CTA), `WelcomeScreen` (`/welcome`, guest entry), `IntroScreen` (`/intro`, 3 calm slides), `LanguageScreen` (`/language`, English only — fully translated), `LocationRationaleScreen` (`/location-rationale`, foreground-only + manual search fallback).
- Built **Auth** (`features/auth/`): `AuthRepository`, `ApiAuthRepository` (`POST /auth/otp/{request,verify}`, `PATCH /users/me`, zero fake OTP bypass), `AuthController`, `LoginScreen` (`+91` 10-digit validation + guest link), `OtpScreen` (sandbox-labelled warning banner when `isSandbox`), `ProfileSetupScreen` (optional display name + `[TBD: REQUIRES HUMAN VERIFICATION]` legal placeholders).
- Built **Rest of Garage** (`features/garage/`): `GarageRepository`, `ApiGarageRepository` (`GET/PATCH/DELETE /users/me/vehicles`), `GarageController`, `GarageListScreen` (guest sync banner, `Primary EV` / `Set as primary`, `Unverified` badges, bottom nav, all 9 states), `VehicleDetailScreen` (connectors, tabular AC/DC kW, `Unverified` disclaimer, confirm remove dialog). Wired `AddVehicleScreen` confirm action to add directly into `garageControllerProvider`.
- Added dev-only `flavors/dev/dev_step4_fixtures.dart` (`DevAuthRepository` sandbox-only, `DevGarageRepository` fictional `DEV_SEED_UNVERIFIED` EVs), updated `dev_router.dart`, `main_dev.dart`, and release `core/routing/app_router.dart` (`0` `flavors/dev` imports, `show ProfileScreen, SupportScreen` from legacy `v1_screens.dart`).
- Expanded `app_en.arb` to `229` keys and added `test/step4_onboarding_garage_test.dart`.
- Static verification passed across `64` Dart files (`all l10n.*` valid, all imports resolved, `0` dev leaks, `0` sandbox bypasses in release `lib/`, `0` hardcoded colors/dead callbacks/`₹0`/`flutter_gen`).

### Blocked
- `flutter gen-l10n`, `flutter analyze`, `flutter test`, golden tests, and screenshots **NOT run** (`BLK-002`–`BLK-004`).

## [Unreleased] — UI-Only Track Step 3: Search, Filters & Saved (2026-12-25)

*UI-only track — does not change backend phase gates of `SPEC.md`.*

### Added / Changed
- Added `StationFilterState` (7 dimensions: compatibility, connector, AC/DC, min kW, availability, operator, freshness) and `RecentSearchesNotifier` in `features/discovery/`; extended `StationCardData` with optional `operatorName`, `connectorLabels`, `currentModes`.
- Replaced `HomeQuickFilterSheet` with full scrollable `StationFiltersSheet` (all 7 filter groups, dynamic connectors/operators from repository, tabular kW, Clear all + `Apply (N)` sticky bar).
- Added dedicated manual `SearchScreen` (`/search`) with in-memory recent searches, filter chip, lazy `ListView.builder`, and all 9 `ScreenDataState` views.
- Added `showConnectorDetailSheet` and `showTariffBreakdownSheet` (`features/station_details/presentation/widgets/station_detail_sheets.dart`) wired from Station details rows & `"View breakdown"` action (missing prices always `"Price not available"`).
- Built `features/saved/` (`SavedStationsRepository`, `ApiSavedStationsRepository` for `GET/POST/DELETE /api/v1/saved-stations`, `SavedController` synced with `savedStationIdsProvider`, `SavedStationsScreen` with guest sync banner, Remove + Undo SnackBar, empty CTA, bottom nav, and all 9 states).
- Added dev-only `flavors/dev/dev_step3_fixtures.dart`, populated fictional operators/connectors/modes in `dev_step2_fixtures.dart`, updated `dev_router.dart`, `main_dev.dart`, and release `core/routing/app_router.dart` (`0` `flavors/dev` imports).
- Expanded `app_en.arb` to `167` keys and added `test/step3_discovery_saved_test.dart`.
- Static verification passed across `52` Dart files (`0` stale Step 2 filter refs, all `l10n.*` valid, all imports resolved, `0` dev leaks, `0` hardcoded colors/dead callbacks/`₹0`/`flutter_gen`).

### Blocked
- `flutter gen-l10n`, `flutter analyze`, `flutter test`, golden tests, and screenshots **NOT run** (`BLK-002`–`BLK-004`).

## [Unreleased] — UI-Only Track Step 2: 3 Main Screens (2026-12-25)

*UI-only track — does not change backend phase gates of `SPEC.md`.*

### Added / Changed
- Moved shared charging models (`CompatibilityVerdict`, `AvailabilityKind`, `FreshnessKind`, `StationCardData`) to `core/domain/charging_models.dart`, added `core/domain/saved_stations_state.dart`, and added `apiBaseUrlProvider`/`apiClientProvider` (`String.fromEnvironment('API_BASE_URL')`).
- Upgraded `core/map_adapter.dart` (`SandboxMapAdapter`) into a labelled calm-grid AMOLED placeholder with shape+icon+color `StationMapMarker` and `StationClusterMarker` pins (zero blur, zero paid/OSMF calls).
- Built **Home** (`features/discovery/`): `DiscoveryQuery`/`StationDiscoveryRepository`, `ApiStationDiscoveryRepository` (`GET /api/v1/chargers/{nearby,search}`), `DiscoveryController`, `HomeScreen` (`RepaintBoundary` map, solid top controls, `"Add your EV to check fit"`, inline search, quick-filter sheet, map/list toggle, `DraggableScrollableSheet` snapping at `22% / 50% / 90%`, lazy `ListView.builder`).
- Built **Station details** (`features/station_details/`): `ApiStationDetailsRepository` (`GET /api/v1/chargers/:id{,/connectors,/tariffs}`), `StationDetailController` (Riverpod 3.0 constructor-injected `.family`), `StationDetailsScreen` (verdict + reason → availability/freshness → price breakdown → connectors → hours & access → source & reports; sticky Navigate/Save/Report bottom bar).
- Built **Add vehicle** (`features/garage/`): `ApiVehicleCatalogRepository` (`GET /api/v1/vehicles/{manufacturers,models,variants}`), `AddVehicleController`, `AddVehicleScreen` (`Make → Model → Variant → Confirm`, search, `PopScope` Android back, `"Unverified"` badges, AC/DC tabular kW ratings).
- Added dev-only `flavors/dev/{dev_step2_fixtures,dev_state_switcher,dev_router}.dart` (fictional names, `DEV_SEED_UNVERIFIED`, all 9 `ScreenDataState` switcher) wired only from `lib/main_dev.dart`, and updated release `core/routing/app_router.dart` (0 `flavors/dev` imports).
- Expanded `app_en.arb` to `125` keys and added `test/step2_main_screens_test.dart` (100% 412 dp, 200% 320 dp with `scrollUntilVisible`, wizard flow, all 9 states).
- Verified via Node static suite: `ARB=125`, all `l10n.*` keys valid, `43/43` Dart files import-resolved, `0` dev-flavor leaks, `0` hardcoded colors/dead callbacks/`₹0`/`flutter_gen`.

### Blocked
- `flutter gen-l10n`, `flutter analyze`, `flutter test`, golden tests, and screenshots **NOT run** (`BLK-002`–`BLK-004`).

## [Unreleased] — UI-Only Track Step 1: Tokens & Component Gallery (2026-12-25)

*UI-only track — does not change backend phase gates of `SPEC.md`.*

### Added / Changed
- Updated `packages/brand-config` (`src/tokens.ts`, `lib/design_tokens.dart`, `scripts/verify-tokens.mjs`): added `inputOutline` (`#6E7785`) and `focusOutline` (`#8AE0A3`), switched typography to `Noto Sans` + `Noto Sans Devanagari` (`28/22/16/14/12`), radii (`card: 12`, `sheet: 24`, `chip: 999`), motion (`150/200/250 ms`). Verified `keys=14, pairs=22, TS<->Dart parity OK` and `brand-config` TypeScript build.
- Bundled 8 local OFL TTFs (`NotoSans-*` and `NotoSansDevanagari-*`) plus `apps/mobile/assets/fonts/OFL-ATTRIBUTION.md`.
- Configured `apps/mobile/l10n.yaml` (without removed `synthetic-package` flag) and `apps/mobile/lib/l10n/app_en.arb` (`59` English keys).
- Added `apps/mobile/lib/core/{theme,widgets,routing}/` (`app_tokens.dart`, `app_theme.dart`, `compatibility_badge.dart`, `availability_pill.dart`, `app_buttons.dart`, `app_chips.dart`, `station_marker.dart`, `station_card.dart`, `state_views.dart`, `sample_data_banner.dart`, `app_router.dart`).
- Added `ComponentGalleryScreen` (`features/gallery/`) reading strictly from `GalleryPreviewRepository`, dev-only `flavors/dev/dev_gallery_fixtures.dart` (`DEV_SEED_UNVERIFIED`, fictional stations), `lib/main_dev.dart`, and clean release `lib/main.dart` (0 `flavors/dev` imports).
- Removed stale duplicates (`lib/theme/app_theme.dart`, `lib/router/app_router.dart`, `lib/features/state_views/data_state_view.dart`) and updated `test/brand_theme_test.dart` & `features/screens/v1_screens.dart` to reference `core/` cleanly.
- Authored `test/step1_components_test.dart` (100% 412 dp & 200% 320 dp overflow tests, theme/outline checks, 9 states).

### Blocked
- `flutter gen-l10n`, `flutter analyze`, `flutter test`, golden tests, and emulator/device screenshots **NOT run** (`BLK-002` Flutter/Dart SDK missing, `BLK-003` JDK 21/`ANDROID_HOME` unset, `BLK-004` emulator/AVD missing).

## [Unreleased] — Phases 6–15 (2026-12-25)

### Added
- **Phase 6 (Discovery):** `dedup.service.ts` (multi-signal `ST_DWithin` + `pg_trgm` queue; never auto-merges) and `bench-geo.ts` proving `idx_charging_stations_geo` GiST scan on `10,004` rows (`p50=1.10ms / p95=2.29ms / p99=5.28ms`). Report: `documentation/testing/geo-benchmark-phase6.md`.
- **Phase 7 (Compatibility):** Full pure TS engine (`packages/compatibility/src/index.ts`) + `CompatibilityController` (`POST /compatibility/check`, `GET /compatibility/{vehicle,station}/:id`); **100% Stmts / Branch / Funcs / Lines** (v8 coverage, `8/8` tests).
- **Phase 8 (Community):** `exif-strip.ts` (magic-byte MIME + lossless JPEG/PNG/WebP metadata stripping), `freshness.ts`, `CommunityController` & `SupportController` (`chargers/:id/reports`, evidence upload, `users/me/reports`, `support/tickets`).
- **Phase 9 (Integrations):** `ssrf-guard.ts`, OCPI 2.2.1 mock server & `OcpiV221ProviderAdapter` (`versions`, `credentials`, `locations`, `tariffs`, circuit breaker, rate spacing, `redirect: 'error'`), `sync.service.ts`, and `documentation/integrations/cpo-onboarding.md`.
- **Phase 10 (Admin Console):** Full Next.js 16 App Router AMOLED console (`apps/admin/src/app/page.tsx`) wired to real `/api/v1/admin/*` routes + `phase10-rbac-e2e.spec.ts` proving `401`/`403` across all 12 admin routes and E2E Journey 3.
- **Phase 11 (Hardening):** Verified AES-256-CBC encrypted backup & restore drill (`4|10|9` exact match), `pnpm audit --audit-level=high` (`0` vulnerabilities), static sink & secret scans (`0` hits), and `documentation/security/phase11-hardening-and-compliance.md`.
- **Phase 12 (Beta):** `documentation/deployment/phase12-beta-and-store-checklist.md` (draft Privacy, Terms, Play Data Safety, pilot feedback; blocked on `BLK-002`, `BLK-003`, `BLK-009`).
- **Phase 13 (V1.5 Routes/AI):** `route-planner.service.ts` (`isEstimate: true`, elevation penalty, incompatible filtering), `DisabledAiAdapter`, `documentation/prd/v1.5-routes-ai.md`.
- **Phase 14 (V2 Payments):** `v2-payments.ts` (HMAC-SHA256 webhook check + state machine + `DisabledPaymentsAdapter`), `documentation/database/v2-payments-blueprint.sql` (not applied to V1 DB), `documentation/integrations/v2-payments-rbi-evaluation.md`.
- **Phase 15 (Launch):** `documentation/startup/{business-model,partner-proposals,pitch-deck-outline}.md` and static AMOLED preview `documentation/startup/launch-site/index.html` (all projections labelled; zero invented traction).

## [Unreleased] — Phase 5: Mobile Base (2026-12-25)

### Added
- Authored `apps/mobile/` Flutter base (Material 3 AMOLED theme from `packages/brand-config`, Riverpod 3.5 `Notifier`, GoRouter 18.1 guest-first routing, Dio 5.9 client with `X-Request-Id`/retry/token refresh, `flutter_secure_storage`, `MapProviderAdapter` + `SandboxMapAdapter`, 9 mandatory `ScreenDataState` banners, V1 screens, widget test).
- Verified package versions against `pub.dev` and Material 3 API against `docs.flutter.dev`.

### Blocked
- `flutter analyze`, `flutter test`, and debug APK build **NOT executed** due to missing Flutter SDK (`BLK-002`) and unset `JAVA_HOME`/`ANDROID_HOME` (`BLK-003`).

## [Unreleased] — Phase 4: Backend Core (2026-12-25)

### Added
- `apps/api/migrations/0001_v1_schema.{up,down}.sql` + transactional runner (`src/db/migrate.ts`), verified `up → down → up` on real PostgreSQL 16 + PostGIS 3.4.
- `documentation/database/retention-policy.md`: Per-table retention and erasure schedule.
- `apps/api/src/db/seed.ts`: Idempotent `DEV_SEED_UNVERIFIED` reference fixtures (roles, permissions, 9 connector standards excluding `BATTERY_SWAP`, 5 pilot regions, 10 vehicle fixtures, sandbox OCPI operator, 4 clearly labelled synthetic stations).
- Auth/OTP/JWT/RBAC (`src/common/crypto.ts`, `src/common/guards.ts`, `src/auth/*`), Users & Garage (`src/users/*`), Vehicle Catalog (`src/vehicles/*`), Chargers & Saved Stations (`src/chargers/*`), and RBAC-gated Admin API (`src/admin/*`).
- Exported 36 OpenAPI paths to `packages/shared-types/openapi.json`.
- Vitest suite `apps/api/test/phase4.spec.ts`: **9/9 passing** (boot guard, JWT attacks, AES-256-GCM, India coord CHECKs, `BATTERY_SWAP` check, OTP → cooldown → wrong code → verify → rotation → reuse-family revocation → garage single-primary → erasure).

## [Unreleased] — Phase 3: Bootstrap (2026-12-25)

### Added
- Enabled `pnpm 12.30.1` via Corepack (`BLK-001` resolved) and scaffolded workspace monorepo (`packages/{brand-config,shared-types,compatibility}`, `apps/{api,admin,mobile}`, `infra/{docker,backups}`, `.github/workflows/{ci,release-manual}.yml`).
- Hardened supply-chain install policy in `pnpm-workspace.yaml` (`onlyBuiltDependencies`/`approve-builds`: allowed `esbuild`, denied `@scarf/scarf` telemetry and `msgpackr-extract`).
- Started Docker Compose (`postgis/postgis:16-3.4`, `redis:7-alpine`, `rustfs/rustfs:latest`) bound to `127.0.0.1:{5442,6389,9010,9011}` (`BLK-006` resolved) — all 3 healthy.
- Added `.env.example`, `SECURITY.md`, root `CHANGELOG.md`, `infra/backups/{backup.sh,restore.sh,README.md}`, and `documentation/architecture/maps-evaluation.md`.
- Verified live NestJS 12 ESM API `/api/v1/health` (`200 OK`, PostGIS 3.4 + Redis up, Helmet headers, `X-Request-Id` envelope) and Next.js 16.5.3 admin production build.

## [Unreleased] — Phase 2: Design System (2026-12-25)

### Added
- `documentation/startup/brand-candidates.md`: 24 original brand candidates (all marked `UNVERIFIED` pending human domain/handle/trademark search).
- `packages/brand-config`: TS + Dart runtime brand config (`[BRAND_NAME]`, `com.example.evplatform.placeholder`) and exact `SPEC.md` §8 AMOLED dark tokens, with `scripts/verify-tokens.mjs` confirming TS↔Dart parity and WCAG AA contrast (`15/15` pairs `>=5.88:1`, `UNKNOWN` mapped to `muted`, never `accent`).
- `documentation/prd/wireframes.md`: V1 mobile & admin console wireframes and 9 mandatory data-screen states.

## [Unreleased] — Phase 1: Research & PRD (2026-12-25)

### Added
- `documentation/research/competitor-analysis.md`: 12-dimension analysis of IONAGE, MyMotor, Statiq, Bolt.Earth, eHUB by MG, Kazam, Tata Power EZ Charge, PlugShare, Jio-bp pulse, Ather Grid, Unified Bharat e-Charge (UBC), and Government interoperability work (MoP Sept 2024 & Jan 2025 BSS guidelines, PM E-DRIVE, BEE EV Yatra, BIS `IS 17017 Part 2/Sec 7` LECCS), with `[FACT]`/`[UNKNOWN]`/`[ASSUMPTION]` separation and dated retrieval (`2026-12-25`).
- `documentation/research/market-opportunity.md`: FY2025–FY2026 Vahan EV registration breakdown, public charging station count caveats (stations vs points), battery swapping scale, pilot region hypotheses (Jaipur, Kota, Jaipur–Kota corridor, Delhi NCR, Rajasthan), and regulatory watchlist.
- `documentation/prd/mvp-prd.md`: Mission, principles, differentiators, V1/V1.5/V2/human-gated boundaries, Personas A–E with journeys and testable acceptance criteria (`AC-A1`..`AC-E4`), NFRs, and open human decisions.

## [Unreleased] — Phase 0: Foundation (2026-12-25)

### Added
- Created repository root at `/home/shan/.gemini/antigravity/scratch/ev-charging-platform` and initialized local Git branch `main` (no commits pushed, no remote configured).
- Saved `SPEC.md` verbatim at repo root.
- Added `.gitignore` excluding secrets, `.env*` (except `.env.example`), keystores, build outputs, local dumps, and caches.
- Completed non-destructive environment audit (Git, Node, npm/Corepack, pnpm, Docker/Compose & occupied ports, Flutter/Dart, JDKs, Android SDKs, emulator/AVD, KVM, RAM/disk, supporting CLI tools, and 33 spec-listed skills).
- Created governance and planning docs: `AGENTS.md`, `STATE.md`, `TASKS.md`, `ROADMAP.md`, `README.md`.
- Created documentation structure under `documentation/` (`prd`, `architecture`, `api`, `database`, `integrations`, `security`, `testing`, `deployment`, `research`, `startup`, `decisions`, `changelog`).
- Added `documentation/BLOCKERS.md`, `documentation/architecture/system-design.md`, `documentation/architecture/risks.md`, `documentation/architecture/dependencies.md`, `documentation/deployment/setup-guide.md`, and `documentation/decisions/ADR-0001-stack-and-orm.md` (`PROPOSED`).

### Gaps Logged (Not Modified)
- `pnpm` missing (`BLK-001`), Flutter/Dart missing (`BLK-002`), `JAVA_HOME`/`ANDROID_HOME` unset with older `/usr/bin/adb` shadowing `~/.android/sdk` (`BLK-003`), Android emulator/AVD missing (`BLK-004`), 7.4 GiB RAM constraint (`BLK-005`), Docker host port collisions (`BLK-006`), 2 missing skills (`insecure-defaults`, `static-analysis`) (`BLK-007`).
