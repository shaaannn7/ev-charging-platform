# Pitch Deck Outline & Demo / Support Playbook — `[BRAND_NAME]`

> **Honesty Rule (`SPEC.md` §0 rule 1):** Every figure cited is sourced from [market-opportunity.md](../research/market-opportunity.md) (`2026-12-25`). Zero invented users, MRR, signed CPOs, or coverage maps.

## 10-Slide Pitch Deck Outline (Ready for `pptx-official` generation post-brand approval)
1. **Cover:** `[BRAND_NAME]` — Universal, compatibility-first EV charging discovery for India (2W, 3W, 4W).
2. **The Problem:** App/wallet fragmentation, stale "ghost" statuses, connector & access confusion, failed-session refunds (`competitor-analysis.md`).
3. **Why Now:** FY26 India EV registrations reached ~2.45M–2.55M (+25% YoY; ~87% 2W/3W); MoP 2024 & Jan 2025 BSS guidelines; PM E-DRIVE ₹2,000 Cr; UBC Nov 2026 pilot deferral proves data hygiene & UX remain unsolved.
4. **The Product:** Compatibility-first engine (`100%` branch coverage), provenance & freshness badges (`UNKNOWN` never shown as `AVAILABLE`), free wallet-free V1, community verification.
5. **First-Class 2W/3W & Swap Support:** `LECCS` (`IS 17017 Part 2/Sec 7`), `16A` portable warnings, `BATTERY_SWAP` separate from plug connectors.
6. **Live Technical Proof (Local V1):** PostGIS GiST `p95=2.29ms` @ 10,004 rows; OCPI 2.2.1 mock adapter; SSRF/JWT/RBAC/EXIF-strip security verified; encrypted backup/restore verified.
7. **Pilot Wedge (Hypotheses):** Jaipur, Kota, Jaipur–Kota corridor (NH 52), Delhi NCR, rest of Rajasthan — accuracy-first field verification before scaling.
8. **Business Model:** Core discovery free; V1.5+ premium routing/analytics, labelled sponsorships, referrals, fleet/OEM/white-label; V2 partner-gated commission.
9. **Regulatory & Risk Discipline:** DPDP controls, Play Store Data Safety, MoP/BSS alignment, RBI PA caution before any V2 fund collection.
10. **Ask & Milestones:** Brand/trademark approval, field verification sprint in Pilot #1, first 1–2 CPO OCPI sandbox agreements, Android beta launch.

## Demo Script (Honest Local Environment)
1. Show `packages/brand-config` WCAG AA verification (`15/15` pass).
2. Show `packages/compatibility` test output (`100%` branch coverage: 120 kW charger capped to 50 kW; `UNVERIFIED` → `UNKNOWN`; `BATTERY_SWAP` mismatch → `INCOMPATIBLE`).
3. Show `GET /api/v1/health` live against PostGIS 3.4 + Redis + RustFS.
4. Show `apps/admin` dark AMOLED console connecting with admin JWT (real DB counts only; `403` for non-admin user).
5. Show Journey 3: submit report → EXIF-stripped evidence → approve in admin → station updates to `USER_REPORTED` + audit log written.

## Support Process (V1 Baseline)
- Intake via `POST /api/v1/support/tickets` (in-app) and approved support email placeholder (`support@example.invalid` until domain approved).
- Triage daily in Admin Console; P1 safety/wrong-location reports escalated first; data-erasure requests tracked against DPDP timeline `[TBD: REQUIRES HUMAN VERIFICATION]`.
