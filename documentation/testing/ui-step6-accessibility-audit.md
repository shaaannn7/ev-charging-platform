# UI-Only Track — Step 6 Polish, Accessibility & Release-Isolation Audit

- **Date:** 2026-12-25 (IST)
- **Track:** UI-only (`apps/mobile/`). Does **not** alter backend phase gates of `SPEC.md`.
- **Runtime status (Updated 2026-12-25):** **VERIFIED on Flutter `3.50.4` (Dart `3.14.4`)** installed at `~/development/flutter` (SHA-256 verified).
  - `flutter pub get`: `79` dependencies resolved.
  - `flutter gen-l10n`: succeeded.
  - `flutter analyze --no-fatal-infos`: **`0` errors, `0` warnings** (`54` `info` notices from Flutter `3.47+` `package:flutter/material.dart` → `package:material_ui/material_ui.dart` split-package deprecation).
  - `flutter test --reporter expanded`: **`22/22` passed** (including `100%` `412 dp` and `200%` `320 dp` overflow tests across all 6 test files).
  - Still pending: golden PNG baselines, TalkBack manual walkthrough, and Android emulator/USB device screenshots (`BLK-004`, 0 devices attached).

## 1. Release Build Sample-Data Isolation Proof (Static Graph)

- **Entrypoint audited:** `apps/mobile/lib/main.dart`
- **Transitive local Dart files reachable:** **`59`**
- **Files in `apps/mobile/lib/` NOT reachable from `lib/main.dart` (`10`):**
  1. `lib/features/gallery/domain/gallery_models.dart`
  2. `lib/features/gallery/presentation/component_gallery_screen.dart`
  3. `lib/flavors/dev/dev_gallery_fixtures.dart`
  4. `lib/flavors/dev/dev_router.dart`
  5. `lib/flavors/dev/dev_state_switcher.dart`
  6. `lib/flavors/dev/dev_step2_fixtures.dart`
  7. `lib/flavors/dev/dev_step3_fixtures.dart`
  8. `lib/flavors/dev/dev_step4_fixtures.dart`
  9. `lib/flavors/dev/dev_step5_fixtures.dart`
  10. `lib/main_dev.dart`
- **Forbidden dev/sample tokens scanned across all 59 release files:** `flavors/dev`, `DEV_SEED_UNVERIFIED`, all fictional station/operator/vehicle names, `dev-user-sandbox`, `dev-sample-`, `DevStateSwitcherFrame`, all `Dev*Repository`/`DevPhotoEvidencePicker` classes, and `Sandbox OTP mode`.
- **Result:** **`0` leaks found.**

## 2. Design System & Contrast Verification

Verified live via `node packages/brand-config/scripts/verify-tokens.mjs` and `pnpm --filter @evplatform/brand-config build`:
- **TS ↔ Dart parity:** `14/14` keys match identically.
- **Text contrast (WCAG AA `>= 4.5:1`):**
  - `text` `#F5F6F7`: `18.30:1` (bg), `17.04:1` (surface), `15.62:1` (elevated)
  - `muted` `#9299A3`: `6.89:1` (bg), `6.42:1` (surface), `5.88:1` (elevated)
  - `accent` `#8AE0A3`: `12.52:1` (bg), `11.65:1` (surface), `10.68:1` (elevated)
  - `warning` `#F5B95C`: `11.30:1` (bg), `10.52:1` (surface), `9.64:1` (elevated)
  - `error` `#F07878`: `7.23:1` (bg), `6.73:1` (surface), `6.17:1` (elevated)
  - `onAccent` / `onWarning` / `onError` (`#090A0C`): `12.52:1`, `11.30:1`, `7.23:1`
- **Non-text outline contrast (WCAG 2.1 SC 1.4.11 `>= 3.0:1`):**
  - `inputOutline` `#6E7785`: `4.38:1` (bg), `4.07:1` (surface), `3.73:1` (elevated)
  - `focusOutline` `#8AE0A3`: `11.65:1` (surface)
  - Decorative `border` `#272C33` is strictly restricted to non-interactive cards/dividers.

## 3. Accessibility & Polish Audit Findings (Fixed & Open)

### Fixed in Step 6
- Added explicit AMOLED & accessible Material 3 themes in `core/theme/app_theme.dart`: `TextButtonThemeData` (`48 dp` min + `MaterialTapTargetSize.padded`), `SwitchThemeData`, `CheckboxThemeData`, `RadioThemeData`, `DialogThemeData`, and `SnackBarThemeData` (all using `inputOutline`, `accent`, `onAccent`, `elevated`).
- Wired `sampleDataTooltip` via `Tooltip` inside `core/widgets/sample_data_banner.dart`.
- Removed `9` obsolete unused ARB keys (`homeQuickFiltersTitle`, `homeQuickFilterCompatibleOnly`, `homeQuickFilterCompatibleSubtitle`, `homeQuickFilterMoreNote`, `homeClearFilters`, `homeApplyFilters`, `stationDetailsReportQueued`, `stationDetailsBackToHome`, `searchOpenFullTooltip`).
- Added explicit `ConstrainedBox(minHeight: AppSpacing.minTouchTarget)` to `_GarageVehicleCard` (`garage_list_screen.dart`).

### Verified Clean Across All 59 Release Files
- **0** raw UI strings inside presentation widgets.
- **0** V1.5/V2 creep (`route planning`, `Razorpay`, `UPI`, `FCM`), **0** jargon (`Mode 1–4`), **0** `BackdropFilter` / blur over map, **0** decorative gradients, **0** neon glow / `BoxShadow`.
- **0** raw `IconButton()` (all use `AccessibleIconButton` with `48 dp` + tooltip + `Semantics`).
- **0** hardcoded numeric `fontSize` (scale strictly `28 / 22 / 16 / 14 / 12`).
- **0** raw `Duration(milliseconds:)` (animations go through `evMotionDuration` honoring `MediaQuery.disableAnimationsOf`).
- **0** `GestureDetector` without `Semantics`.
- **0** dead `() {}` callbacks and **0** `₹0` literals.
- **0** oversized files (`account_screens.dart`: `374` lines; `home_screen.dart`: `367` lines).

### Open Items (Tracked Honestly)
1. **Runtime verification (`BLK-002`–`BLK-004`):** `flutter gen-l10n`, `flutter analyze`, `flutter test`, golden tests (`100%` & `200%`), TalkBack swipe-order check, and physical device screenshots.
2. **Data-layer English fallbacks (`12` lines):** Missing API strings in `api_account_repository.dart` (`'Open'`), `api_reports_repository.dart` (`'Pending review'`), and `api_station_details_repository.dart` (`'Fast charging (DC)'`, `'Hours not listed'`, etc.). Revisit when adding a second translated locale.
3. **Map & native plugins:** `SandboxMapAdapter` placeholder awaits map provider/API key; `Navigate` uses `Clipboard` (`geo:lat,lng`) until `url_launcher` is verified via `pub get`; photo evidence uses `PhotoEvidencePicker` placeholder until `image_picker` is verified.
4. **Legal & font notice:** Terms & Privacy remain `[TBD: REQUIRES HUMAN VERIFICATION]`; confirm full OFL-1.1 license text (`OFL.txt`) ships in app licenses before store release.

## 4. Verification Commands Once Flutter SDK Is Installed

```bash
cd apps/mobile
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
# Dev flavor preview (with Sample data banner & state switcher):
flutter run -t lib/main_dev.dart
# Release build check (no sample data, requires real API_BASE_URL):
flutter build apk --release -t lib/main.dart --dart-define=API_BASE_URL=https://YOUR_API_HOST/api/v1
```
