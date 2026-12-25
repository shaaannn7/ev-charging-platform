# Phase 12 — Android Beta Readiness & Store Checklist (`[BRAND_NAME]`)

> **Status:** **`BLOCKED_ENV` / `HUMAN_GATED`** — Release APK/AAB signing & Play Console submission require:
> 1. Flutter SDK + JDK 21 + Android SDK env (`BLK-002`, `BLK-003`).
> 2. Approved brand name, domain, trademark, and final Android `applicationId` (`BLK-009`).
> 3. Release signing keystore (never committed; inject via CI secret manager / local `key.properties`).
> 4. Legal counsel approval of Privacy Notice & Terms (`[TBD: REQUIRES HUMAN VERIFICATION]`).

## Draft Privacy Notice Outline (`[TBD: REQUIRES HUMAN VERIFICATION]`)
- **Data collected:** Phone number (`+91` E.164, for OTP auth only), optional name/email, selected garage vehicles, saved stations, submitted reports & photos (EXIF/GPS stripped before storage), foreground GPS coordinates (never stored as continuous track; zero background tracking), device/session metadata for security.
- **Data NOT collected:** Background location, SMS inbox, contacts, payment cards (in V1).
- **User rights:** Export (`GET /api/v1/users/me/export`), revoke devices (`POST /api/v1/auth/logout-all`), erase account (`DELETE /api/v1/auth/account`).
- **Retention:** Per [retention-policy.md](../database/retention-policy.md).

## Draft Terms of Service Outline (`[TBD: REQUIRES HUMAN VERIFICATION]`)
- Discovery information is aggregated from CPOs, sandbox/community inputs, and field checks — always shows provenance & freshness; drivers must confirm on-site access, safety, tariff, and vehicle limits before charging.
- V1 does **not** process payments or start charging sessions.
- Community reports must be accurate and lawful; moderators may reject reports or suspend abusive accounts.

## Draft Google Play Data Safety Matrix (V1)
| Data Type | Collected | Shared w/ 3rd Parties | Purpose | Ephemeral / Notes |
|---|---|---|---|---|
| Approximate/Precise Location (Foreground only) | Optional | No | Nearby charger discovery | Never tracked in background; manual search fallback |
| Phone number | Only on sign-in | SMS OTP provider only | Auth & abuse prevention | Guest browsing requires zero phone number |
| Photos | Optional | No (S3 private bucket) | Community station reports | EXIF stripped on upload |
| Crash logs / diagnostics | Optional (add SDK in Phase 12) | Crash vendor if enabled | Stability | Scrub PII/tokens before sending |

## Pilot Feedback & Crash Monitoring Plan
- Pilot cities (hypotheses): Jaipur, Kota, Jaipur–Kota corridor (NH 52), Delhi NCR, rest of Rajasthan.
- Track: report resolution time, verified vs ghost-station ratio, search-to-compatible rate, API p95, mobile crash-free sessions (4–6 GB devices).
- **Exit gate (`SPEC.md` §13) remaining items before public Beta:** Run `flutter analyze`, `flutter test`, reproducible signed APK/AAB build, and Journeys 1–3 on physical Android hardware.
