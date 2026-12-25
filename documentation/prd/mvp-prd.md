# MVP Product Requirements Document (PRD) — `[BRAND_NAME]`

- **Date:** 2026-12-25 (IST)
- **Phase:** Phase 1 — Research & PRD
- **Target Platform:** Android-first (Flutter); iOS, web, and B2B deferred
- **Brand Rule (`SPEC.md` §0 rule 4):** `[BRAND_NAME]` and application ID come exclusively from `packages/brand-config` until approved.

---

## 1. Mission, Principles & Differentiators (`SPEC.md` §0, §3)
**Mission:** One app to find, compare, and navigate to EV chargers across networks, matched to the user's exact vehicle (`2W`, `3W`, `4W`).

**Product Principles:**
1. Accuracy over quantity.
2. Show provenance (`source_type`, `source_name`, `verified_at`) and freshness (`LIVE`, `RECENTLY_UPDATED`, `OUTDATED`, `USER_REPORTED`, `UNVERIFIED`) everywhere.
3. Swappable providers and maps (adapters for CPO/OCPI, OTP, Maps/Geocoding, S3, AI, Payments).
4. Plain language for drivers (explain *why* a charger matches, is conditional, or is incompatible).
5. Security and privacy before convenience.

**Core Differentiators (grounded in Phase 1 competitor gaps):**
1. Variant-specific compatibility (2W/3W/4W, kW cap, voltage, adapters, portable chargers, access rules).
2. Qualitative reliability indicators in V1 (no unvalidated numeric score).
3. Neutral multi-network view with **zero prepaid wallet lock-in** in V1.
4. First-class 2W/3W support (LECCS `IS 17017 Part 2/Sec 7` `[verify edition on BIS portal]`, Bharat AC/DC, 16A 3-pin, proprietary OEM, and `BATTERY_SWAP` kept separate as a **service type**).
5. Clear, structured tariff breakdown (never hidden tax/idle fees when provided by source).
6. Community verification with photo evidence, EXIF stripping, and human admin moderation.

---

## 2. Release Tier Boundaries (`SPEC.md` §2)

| Tier | Included Scope | Explicitly Excluded |
|---|---|---|
| **V1 (Phases 0–12)** | Auth (OTP + guest browsing), profile, garage (multi-vehicle + 1 primary), vehicle & connector catalog, compatibility engine (`100%` branch coverage), canonical charger DB, discovery (map/list/search/filters), details, availability & freshness, tariffs, saved stations, community reports & evidence, support tickets, admin console, sandbox OCPI 2.2.1 (`versions`, `credentials`, `locations`, `tariffs`) | Live payments, wallets, charging session start/stop, OCPP server, route planning, FCM, AI helpers, background location tracking, invented numeric reliability scores |
| **V1.5 (Phase 13, post-V1 beta)** | SoC-aware route planning (all outputs labelled estimates), FCM notifications, analytics, grounded AI helpers (behind adapter; never invents price/availability/compatibility) | Live CPO charging/billing unless authorized |
| **V2 (Phase 14, partner-gated)** | Sessions, payments, refunds, receipts, settlements — **interfaces & blueprints only** until authorized credentials & RBI PA legal clearance exist | Unauthorized third-party fund collection |
| **Human-gated** | Legal policies, DPDP/MoP/Play Store/RBI PA compliance sign-off, brand name/trademark, commercial claims (`[TBD: REQUIRES HUMAN VERIFICATION]`) | Automated legal/commercial assertions |

---

## 3. Personas, User Journeys & Testable Acceptance Criteria

### Persona A — Scooter Commuter (`2W`)
- **Profile:** Daily urban commuter in Jaipur/Kota/Delhi NCR riding an electric scooter (e.g., Ather 450/Rizta, TVS iQube, Bajaj Chetak, Ola S1 — all `UNVERIFIED` fixtures until checked against OEM specs). Needs quick, compatible destination or LECCS top-up without carrying guessing anxiety.
- **Primary Journey (Maps to E2E Journey 1):**
  1. Opens app in Guest mode or verifies phone via OTP (`+91` E.164).
  2. Adds exact scooter make/model/variant to Garage and sets it as primary.
  3. Views home map + nearby list filtered to compatible chargers for that variant.
  4. Inspects a station: sees compatibility badge (`COMPATIBLE` / `CONDITIONAL`), max usable kW (`min(vehicle, connector)`), whether a portable charger/adapter is required, public vs society access, availability + freshness, tariff, and source.
  5. Taps Navigate → hands off cleanly to device map/navigation app.
- **Testable Acceptance Criteria:**
  - `AC-A1`: Given a `2W` vehicle with `LECCS` only (or `UNVERIFIED` spec), a `CCS2`-only station is marked `INCOMPATIBLE` (never recommended); unverified specs return `UNKNOWN`, never `COMPATIBLE`.
  - `AC-A2`: Given a `16A` `IS_1293_16A_3PIN` socket requiring the rider's portable charger, status returns `CONDITIONAL` with a plain-language limitation note.
  - `AC-A3`: A station with `availability = UNKNOWN` never renders as `AVAILABLE` or green.
  - `AC-A4`: Selecting a primary vehicle updates home badges, filter defaults, and `maxPowerKw` deterministically without showing dead controls.

### Persona B — Car Owner (`4W`)
- **Profile:** Urban & weekend SUV/hatchback EV owner (e.g., Nexon EV, Tiago EV, ZS EV, XUV400, Kona — `UNVERIFIED` fixtures). Wants fast CCS2 comparison without downloading 6 CPO apps or locking money into stuck wallets.
- **Primary Journey (Maps to E2E Journey 2):**
  1. Denies GPS location permission (or turns GPS off).
  2. Uses manual city/area search (e.g., "Vaishali Nagar, Jaipur" or "Gurugram").
  3. Filters by `COMPATIBLE`, `DC`, `min kW >= 30`, `operator`, and `freshness`.
  4. Compares two nearby multi-operator stations side by side (connector counts, capped speed, tariff components, qualitative reliability, recent reports).
  5. Attempts to Save → prompted to sign in via OTP if guest → saves station once authenticated.
- **Testable Acceptance Criteria:**
  - `AC-B1`: When location permission is denied, manual search fallback works with zero crash, zero background location prompt, and clear `permission_denied` UI state.
  - `AC-B2`: A `120 kW` CCS2 charger matched to a `50 kW`-max 4W vehicle returns `COMPATIBLE` with `maxPowerKw = 50` and explains the vehicle caps charging speed.
  - `AC-B3`: A station flagged as fleet-reserved or hotel-guest-only displays its `access_restriction` and never implies guaranteed public entry just because the plug fits.
  - `AC-B4`: Guest users can browse/search/filter freely; Save, Report, and Sync require OTP login (`401` enforced server-side).

### Persona C — Delivery Rider (`2W` / `3W`, Plug-In vs Battery Swap)
- **Profile:** High-utilization gig rider (food/parcel/e-commerce/e-rickshaw) in Delhi NCR or Jaipur/Kota. Time-sensitive, budget Android phone (4–6 GB RAM), spotty 3G/offline zones. Uses either plug-in AC/DC or a **proprietary battery swap** network (e.g., Battery Smart, SUN Mobility).
- **Primary Journey:**
  1. Adds a `TWO_WHEELER` or `THREE_WHEELER` commercial vehicle specifying whether it is **plug-in** or **swap-capable** (with operator network if applicable).
  2. Filters nearby results specifically for matching charging mode (`plug-in` vs `BATTERY_SWAP` **service type**, never conflated with physical plug connectors).
  3. Uses cached station list on weak 3G/offline connection and views last-updated timestamp clearly.
  4. Reports a blocked, broken, or offline station quickly with optional photo evidence (auto-stripped of EXIF metadata on upload).
- **Testable Acceptance Criteria:**
  - `AC-C1`: `BATTERY_SWAP` is modelled and queried as a **service type**, never stored inside `connector_standards` / plug connector enum.
  - `AC-C2`: A rider on a proprietary swap network is never told a rival swap network's hub is compatible.
  - `AC-C3`: Under simulated offline/3G mode, app displays cached data with explicit `offline` banner and stale freshness timestamps (never faking `LIVE`).
  - `AC-C4`: Uploading a JPEG/PNG report photo strips EXIF (incl. GPS) before persistence and rejects disallowed MIME types or oversized files with clean error envelope.

### Persona D — Intercity Traveller (`4W` / Long-Range `2W`)
- **Profile:** Plans trips along pilot corridors like **Jaipur–Kota (~NH 52)** or **Delhi–Jaipur**. Needs high-confidence backup stations, restrooms/amenities, and zero surprise downtime.
- **Primary Journey:**
  - **V1:** Uses search + filters along corridor cities to bookmark primary and backup stops, inspecting freshness, connector count, operating hours, and recent user check-in reports.
  - **V1.5 (Phase 13, E2E Journey 4):** Enters origin, destination, start SoC, desired arrival SoC → receives stop plan, energy, time, cost, and alternatives, **all explicitly labelled as estimates**.
- **Testable Acceptance Criteria:**
  - `AC-D1` (V1): Corridor discovery displays `operating_hours`, `connector_counts`, `source_type`, `source_name`, `verified_at`, and recent moderated reports for every saved stop.
  - `AC-D2` (V1): Unverified or `OUTDATED` stations (`>60 min` since sync) are visually distinguished from `LIVE` (`<=5 min` or provider threshold) and `RECENTLY_UPDATED` (`<=60 min`).
  - `AC-D3` (V1.5): Route outputs carry explicit `isEstimate: true` labelling, respect `usable kWh` and `COMPATIBLE` filtering, and reject impossible/incompatible stops.

### Persona E — EV Enthusiast / Community Contributor
- **Profile:** Owns 2+ EVs (e.g., 4W car + 2W scooter), cares deeply about exact power/voltage/protocol specs, and actively verifies newly opened or broken stations (PlugShare-style contributor).
- **Primary Journey (Maps to E2E Journey 3):**
  1. Stores multiple vehicles in Garage and toggles primary active vehicle effortlessly.
  2. Opens Station Details → views raw provenance, protocol/voltage details, tariff components, and qualitative reliability history.
  3. Submits a structured report (broken gun, wrong connector, wrong tariff, duplicate station, ICEd bay, closed hours) with evidence photo.
  4. Tracks report status in `users/me/reports`.
  5. Admin reviews evidence in Admin Console → approves report → canonical station / freshness / duplicate queue updates + immutable audit log entry written.
- **Testable Acceptance Criteria:**
  - `AC-E1`: Users can store multiple vehicles in `user_vehicles` with strictly **one** `is_primary = true` enforced at DB/service level.
  - `AC-E2`: Approved community report updates station visibility/freshness (`USER_REPORTED` where appropriate) and logs moderator action in `audit_logs`.
  - `AC-E3`: Duplicate-station flags enter the admin merge queue; **uncertain matches are never auto-merged**.
  - `AC-E4`: Non-admin callers hitting any `/api/v1/admin/*` route receive HTTP `403`.

---

## 4. V1 Core Functional Requirements Summary
Mapped directly to `SPEC.md` §5–§9:
- **Identity & Auth:** OTP via `OtpDeliveryAdapter` (HMAC/salted hash, 5-min expiry, 5 attempts, cooldown, per-phone & per-IP limits, E.164 `+91` default); guest browse allowed; rotating hashed refresh tokens with reuse detection; device listing & revocation; true account erasure; **production boot guard refuses startup if `OTP_PROVIDER=sandbox`**.
- **Catalog & Compatibility:** Variant-level specs with `VERIFIED | PARTIAL | UNVERIFIED | DEPRECATED`; 9 connector standards (`CCS2`, `TYPE_2_AC`, `CHADEMO`, `GB_T_DC`, `BHARAT_AC_001`, `BHARAT_DC_001`, `LECCS`, `IS_1293_16A_3PIN`, `PROPRIETARY_OEM`); pure TS compatibility engine with **100% branch coverage**.
- **Discovery & Freshness:** PostGIS `GEOGRAPHY(Point,4326)` GiST search rejecting `(0,0)` and out-of-India bounds; `EXPLAIN ANALYZE` GiST proof; 10k rows p95 `<300 ms`; freshness labels (`LIVE`, `RECENTLY_UPDATED`, `OUTDATED`, `USER_REPORTED`, `UNVERIFIED`); qualitative reliability only.
- **Community & Support:** Reports, sanitized EXIF-stripped evidence on S3-compatible storage, duplicate flags, moderation, feedback, support tickets.
- **Integrations:** `ChargingProviderAdapter`, OCPI 2.2.1 (`versions`, `credentials`, `locations`, `tariffs`) against mock server, BullMQ sync with rate limiters, circuit breakers, and redacted logs. No OCPP server.
- **Admin Console:** Real DB metrics only, station CRUD + merge queue, vehicle approval, operator/sync monitor (secrets hidden), report moderation, immutable audit log.

---

## 5. UX States, Performance & Non-Functional Requirements (`SPEC.md` §8, §9, §12)
- **Required states on every data screen:** `loading`, `skeleton`, `empty`, `error`, `offline`, `permission denied`, `retrying`, `success`, `partial`.
- **No dead UI:** Every rendered button/tab/filter executes real logic or is omitted.
- **Mobile target hardware:** 4–6 GB RAM Android devices; isolate map rebuilds; cluster markers; paginate; debounce search; cache locally.
- **Resilience matrix:** small/large screens, low memory, 3G, offline, GPS off, permission denied, backgrounding, process death, battery saver.
- **Latency targets:** Geo query 10k rows p95 `<300 ms`; cached API p95 `<500 ms`.
- **Privacy:** Foreground location only, manual search fallback, **no background tracking**, defined retention per table, EXIF stripping on uploads, no PII or secrets in logs.
- **Pilot discipline:** Model Jaipur, Kota, Jaipur–Kota corridor, Delhi NCR, and rest of Rajasthan in `pilot_regions`, but keep schema national and **never imply coverage where data is unverified**.

---

## 6. Success Metrics (Baseline Hypotheses — Measured Only From Real Pilot Data)
> **Rule (`SPEC.md` §0 rule 1):** Zero target claims presented as achieved traction. Define instrumentation hooks for V1 beta (Phase 12) so real pilot baselines can be recorded:
- `%` of active pilot stations with `verified_at` within 30 days (field/CPO).
- `%` of search/discovery sessions returning `>=1` `COMPATIBLE` or `CONDITIONAL` result (by pilot region & vehicle category).
- Community report resolution turnaround time (median, p95).
- Proportion of reports confirming **accurate** vs **inaccurate/ghost** live status (validates freshness decay & provider quality).
- Geo search p95 latency and mobile crash-free session rate on 4–6 GB devices.

---

## 7. Open Questions Requiring Human Input
1. Final brand name, domain, trademark, and Android application ID (`BLK-009`).
2. Priority pilot city order for first field verification sprint (Jaipur first vs Jaipur–Kota corridor vs Delhi NCR)?
3. Initial vehicle fixture verification priority list (`Nexon EV`, `Tiago EV`, `ZS EV`, `XUV400`, `Kona`, `Ather 450/Rizta`, `iQube`, `Chetak`, `Ola S1` — plus newer high-volume FY26 models like MG Windsor EV or Hero Vida? Confirm scope before Phase 4 seeds).
4. Maps provider decision criteria weighting (Google vs Mappls vs OSM — compared in Phase 3).
5. Legal counsel review triggers for DPDP, MoP guidelines, Play Store Data Safety, and V2 RBI PA (`[TBD: REQUIRES HUMAN VERIFICATION]`).
