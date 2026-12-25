# Design Direction & Wireframes — `[BRAND_NAME]`

- **Date:** 2026-12-25 (IST)
- **Phase:** Phase 2 — Design System
- **Spec Reference:** `SPEC.md` §8 (AMOLED dark, minimal, WCAG AA; no neon glow or heavy blur over maps)

## 1. Design Direction Summary (`frontend-design` / `ui-ux-pro-max`)
- **Aesthetic Name:** *Utilitarian Precision AMOLED* — instrument-grade clarity built for drivers glancing at a phone in harsh sunlight or night highways on 4–6 GB Android devices.
- **DFII Score:** `13 / 15` (`Impact 4 + Fit 5 + Feasibility 5 + Performance 4 − Consistency Risk 5?` → corrected realistic: `Impact 4 + Fit 5 + Feasibility 5 + Performance 5 − Consistency Risk 2 = 17` capped mentally; conservatively `4 + 5 + 5 + 4 − 2`? Wait: Impact 4, Fit 5, Feasibility 5, Performance 4, Consistency Risk 3 ⇒ **`15 − 3 = 12` (Excellent)**).
- **Fonts (non-generic, tabular figures for kW/₹/km):**
  - Display: **Space Grotesk**
  - Body: **Plus Jakarta Sans**
  - Technical readouts (`kW`, `₹/kWh`, `km`, `min`): **IBM Plex Mono** (tabular numerals)
- **Color Tokens (`packages/brand-config`):** `bg #090A0C`, `surface #121418`, `elevated #1A1D22`, `text #F5F6F7`, `muted #9299A3`, `accent #8AE0A3`, `warning #F5B95C`, `error #F07878`, `border #272C33`.
- **Differentiation Anchor:** *Every station card and marker pairs **shape/icon + text + color** (never color alone) to show three truths side-by-side: Compatibility (`FIT` / `CONDITIONAL` / `NO FIT` / `UNKNOWN`), Freshness (`LIVE` / `RECENT` / `OUTDATED` / `USER` / `UNVERIFIED`), and Real Capped Speed (`min(vehicle, charger) kW`). Zero neon glow, zero map glass blur.*
- **Accessibility & Touch:** `48×48dp` minimum touch targets on mobile, `44×44px` on admin web, `>=4.5:1` contrast (verified via `packages/brand-config/scripts/verify-tokens.mjs`), `prefers-reduced-motion` honored, **no emojis as UI icons** (SVG / Material Symbols only).

## 2. Mandatory 9 Data-Screen States (`SPEC.md` §8)
Every data-fetching screen in mobile and admin MUST explicitly design and implement:
1. **`loading`** — Initial route transition progress indicator (subtle bar, `<=200ms`).
2. **`skeleton`** — Surface-matched `#1A1D22` rectangular placeholders reserving exact card height (zero layout jump).
3. **`empty`** — Plain-language explanation + actionable recovery (e.g., "No compatible chargers within 10 km — Expand radius or edit filters").
4. **`error`** — Inline/card `#F07878` error banner with human message, request ID snippet (for support), and `Retry` button.
5. **`offline`** — Persistent non-blocking top strip showing cached timestamp ("Offline — showing data saved 14 min ago; live status may be outdated").
6. **`permission_denied`** — Clear rationale + `Open Settings` CTA + **working manual search fallback** (never trap user!).
7. **`retrying`** — Button shows inline spinner + disabled state with attempt notice ("Retrying...").
8. **`success`** — Live or verified data with explicit provenance/freshness badge.
9. **`partial`** — Main content renders while unavailable sub-section (e.g., tariffs or recent reports) shows localized "Tariff unavailable from source — check on site" instead of hiding the whole screen.

---

## 3. V1 Mobile Screen Map & Wireframes (Android-first)

### 3.1 Onboarding & Auth Flow
```text
[Splash] -> [Welcome] -> [Intro (3 concise slides)] -> [Language (EN / HI placeholder gated)]
   -> [Location Rationale (Foreground only; "Skip — Search Manually" button)]
   -> Choice: [Continue as Guest]  OR  [Login (+91 E.164 phone)] -> [OTP (6 digits, 5-min TTL, cooldown)]
   -> [Profile Setup (name, optional email)] -> [Map Home]
```
- **Rule:** Guest browsing reaches Map Home without forced login. Attempting `Save`, `Report`, or `Sync` prompts OTP Login.

### 3.2 Map Home & Nearby Sheet (Core Screen)
```text
+--------------------------------------------------+
| [BRAND_NAME]   [Location / Search Bar     ] [F]  |  <- Fixed top surface #121418, 1px #272C33
| [Active EV Pill: Nexon EV · 50kW v] [Map | List] |  <- Vehicle switcher & mode toggle (48dp)
+--------------------------------------------------+
|                                                  |
|        MAP VIEW (Adapter: isolated rebuilds)     |
|     Clustered markers (no glow, solid stroke)    |
|     [●5]  [✓ 30kW]  [⚠ Cond.]  [? Unknown]       |
|                                                  |
|                              [Recenter GPS 48dp] |
+--------------------------------------------------+
|  ─────── (Draggable Nearby Sheet #121418) ────   |
|  12 stations · Sorted by Compatible & Distance   |
|  +--------------------------------------------+  |
|  | Station Name · Operator         1.8 km  ♡  |  |
|  | [✓ COMPATIBLE] [LIVE · 2m] [Up to 50 kW]   |  |
|  | CCS2 ×2 · ₹18/kWh · Public · Source: OCPI  |  |
|  +--------------------------------------------+  |
|  | Station Name · Operator         3.4 km  ♡  |  |
|  | [? UNKNOWN SPEC] [UNVERIFIED] [Tariff N/A] |  |
|  +--------------------------------------------+  |
+--------------------------------------------------+
|  [Explore]    [Garage]    [Saved]    [Profile]   |  <- 4 tabs; zero dead tabs
+--------------------------------------------------+
```
- **Filters Bottom Sheet:** Compatibility (`Compatible only` / `Include conditional` / `Show all`), Connector (`CCS2`, `TYPE_2_AC`, `LECCS`, `BHARAT_AC_001`, `BHARAT_DC_001`, `IS_1293_16A_3PIN`, `CHADEMO`, `GB_T_DC`, `PROPRIETARY_OEM`), Service Type (`Plug-in` vs `Battery Swap`), Mode (`AC` / `DC`), Min kW, Availability, Operator, Freshness.

### 3.3 Garage & Vehicle Details
- **Garage:** List of saved `user_vehicles`, clear `PRIMARY` chip (strictly 1), `+ Add Vehicle` CTA.
- **Add Vehicle Stepper:** Make → Model → Variant (shows `VERIFIED` / `PARTIAL` / `UNVERIFIED` badge plainly!) → Save.
- **Vehicle & Connector Details:** Category (`2W`/`3W`/`4W`/`COMMERCIAL`), battery gross/usable kWh, AC & DC max kW, voltage range, supported connectors + adapter/portable charger warnings, source link, `Set as Primary`, `Remove`.

### 3.4 Station Details & Action Sheets
```text
+--------------------------------------------------+
| ←  Station Name                 [Share?] [Save♡] |  <- Only render controls that work
| Operator Name · Public / Access Notice           |
| [✓ COMPATIBLE · Capped at 50 kW]  [LIVE · 2m]    |
| Address · Operating Hours · Open in Maps [Nav →] |
+--------------------------------------------------+
| Connectors (EVSEs)                               |
|  • CCS2 · 60 kW DC · AVAILABLE · Orig: AVAILABLE |
|    Matches Nexon EV (capped at 50 kW)            |
|  • Type 2 AC · 7.4 kW · UNKNOWN · Orig: null     |
+--------------------------------------------------+
| Tariffs & Provenance                             |
|  • ₹18.00/kWh + GST (if known) · Valid from ...  |
|  • Source: OCPI / DEV_SEED_UNVERIFIED · Ver: ... |
+--------------------------------------------------+
| Qualitative Reliability & Recent Reports         |
|  • "2 verified working reports in last 14 days"  |
|  • [Report an Issue]                             |
+--------------------------------------------------+
```
Sub-sheets: `Compatibility Explanation Sheet`, `Tariff Breakdown Sheet`, `Availability & Freshness History Sheet`, `Navigation Handoff` (Android geo/intent chooser).

### 3.5 Community Reports & Support
- **Report Flow:** Select Category (`Not working`, `Occupied/ICEd`, `Wrong connector`, `Wrong tariff`, `Wrong location`, `Access restricted`, `Duplicate station`, `Other`) → Optional note + Photo evidence (preview, EXIF-strip notice) → Confirmation (`Report ID` + pending moderation note) → History (`users/me/reports`).
- **Profile & Settings:** Account details, Notification preferences, Language, Privacy notice, Terms, Support tickets (`list` + `create`), `Export My Data`, `Active Devices / Log Out All`, `Delete Account` (explicit confirmation).

### 3.6 V1.5 & V2 Screens (Documented Only — **NOT rendered in V1**)
- **V1.5 (Phase 13):** Origin, Destination, Start/Target SoC, Route Results (all labelled `ESTIMATE`), Alternatives, Stop Detail, Saved Journeys.
- **V2 (Phase 14, partner-gated):** Payment Methods, Confirm Session, Active Session, Summary, Receipt, Refunds.

---

## 4. Admin Console Wireframes (`apps/admin`, Phase 10)
Desktop-first dark AMOLED dashboard (`#090A0C` canvas, `#121418` cards, `#272C33` 1px borders, `#8AE0A3` active/healthy, `#F5B95C` stale/pending, `#F07878` failures):

```text
+---------------+--------------------------------------------------+
| [BRAND_NAME]  | Page Title              [Env Badge] [Admin User] |
| Admin         +--------------------------------------------------+
| • Dashboard   | KPI Row (Real DB counts only — zero mock stats)  |
| • Stations    | [Users] [Stations] [Verified] [Operators]        |
| • Merge Queue | [Connectors] [Fresh %] [Pending Reports] [Fails] |
| • Vehicles    +--------------------------------------------------+
| • Operators   | Main Table / Moderation Split Pane               |
| • Reports     |  • Filters, pagination, search                   |
| • Sync Health |  • Side drawer for evidence / diff / audit trail |
| • Pilot Regs  |  • Secrets ALWAYS masked/omitted                 |
| • Audit Log   |                                                  |
+---------------+--------------------------------------------------+
```
- **Station Merge Queue:** Shows candidate pairs side-by-side (`ST_DWithin` distance, name similarity, operator, EVSE IDs, connectors) with explicit `Merge`, `Keep Separate`, and `Defer` actions (never auto-merged).
- **Report Moderation:** Photo evidence viewer, station metadata diff, `Approve & Update Station`, `Flag Duplicate`, `Reject`, `Suspend Reporter` (all writing immutable `audit_logs`).
