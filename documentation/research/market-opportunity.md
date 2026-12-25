# Market Opportunity & Pilot Corridor Analysis — India (`[BRAND_NAME]`)

- **Date:** 2026-12-25 (IST)
- **Phase:** Phase 1 — Research & PRD
- **Rule Check (`SPEC.md` §0 rule 1 & §3):** Every numeric claim is tagged `[FACT]` with source/date. Hypotheses, sizing logic, and unverified estimates are explicitly tagged `[ASSUMPTION / HYPOTHESIS]` — **zero fabricated TAM/SAM/SOM projections or invented station counts**. All regulatory items carry `[TBD: REQUIRES HUMAN VERIFICATION]`.

---

## 1. India EV Adoption Snapshot (Verified Vahan Retail Registrations)

| Period | Metric | Verified Figure | Share / Growth | Source & Date |
|---|---|---|---|---|
| **FY2025** (Apr 2024 – Mar 2025) | Total EV registrations | ~1,964,831 units (`[FACT]`) | +17% YoY; ~7.5–8% overall auto penetration | Vahan data via `autocarpro.in` (retrieved `2026-12-25`) |
| FY2025 | Electric 2W (E-2W) | ~1,149,307 units (`[FACT]`) | ~58% of EV market | Same |
| FY2025 | Electric 3W (E-3W) | ~699,062 units (`[FACT]`) | ~35% of EV market | Same |
| FY2025 | Electric 4W / PV | ~108,873 (FY basis) / ~176,980 (CY2025) (`[FACT]`) | ~8% EV mix (rapidly rising) | Same |
| **FY2026** (Apr 2025 – Mar 2026) | Total EV registrations | ~2.45M–2.55M units (`[FACT]`) | +25% YoY; **~8.27%** overall auto penetration | Vahan via `autocarpro.in` / `jmkresearch.com` (retrieved `2026-12-25`) |
| FY2026 | Electric 2W (E-2W) | ~1,401,818 units (`[FACT]`) | ~57.8% of EV market (+21.8% YoY); TVS, Bajaj, Ather >62% share | Same |
| FY2026 | Electric 3W (E-3W) | +~19% YoY (`[FACT]`) | Passenger E-3W alone ~29% of EV market | `jmkresearch.com` (retrieved `2026-12-25`) |
| FY2026 | Electric 4W / PV | ~199,923 units (`[FACT]`) | +84% YoY; Tata ~78,811, JSW MG ~53,089, M&M ~42,721 | `vahanbazaar.in` / `autocarpro.in` / `autocarindia.com` (retrieved `2026-12-25`) |

> **Data caveat:** Slight unit discrepancies (e.g., `24.52 lakh` vs `25.51 lakh` FY26 totals) occur across secondary Vahan compilations depending on reporting cutoffs and L-category/commercial definitions. Direct Vahan Dashboard export should be archived before investor use (Phase 15).

**Strategic Implication (`[ASSUMPTION]`):**  
E-2W (~58%) + E-3W (~29%+) still dominate India's EV fleet by **~87% of unit volume**, while E-4W nearly doubled (+84% YoY) in FY26. Any "universal" India EV charging app that only optimizes for CCS2 electric cars misses the overwhelming majority of daily EV riders — yet 4W intercity drivers have the highest willingness to pay for high-confidence DC fast-charging discovery and route planning. Supporting **2W + 3W + 4W** in one compatibility-first schema serves both volume and high-value segments.

---

## 2. Public Charging & Battery Swapping Infrastructure Context

| Metric | Verified Figure | Source / Date / Caveat |
|---|---|---|
| National public EV charging stations | **52,718** total (~**16,561** fast car stations) (`[FACT]`) | Lok Sabha written reply, Ministry of Heavy Industries, **July 2026** (via `mypowerexperts.com`). Earlier Parliament data cited ~29,151–29,277 (late 2025/early 2026, `pib.gov.in`) — **methodologies & station-vs-point definitions vary!** |
| Top states (earlier MoP/PIB snapshot) | Karnataka ~6,000+, Maharashtra ~4,100+, UP ~2,300+, Delhi ~1,900+, Tamil Nadu ~1,700+ (`[FACT]`) | `pib.gov.in` (earlier cumulative snapshot — exact date to verify directly against PIB release before citing externally) |
| PM E-DRIVE public charging allocation | **₹2,000 crore** targeting ~**72,000** public charging stations (`[FACT]`) | `pib.gov.in` (retrieved `2026-12-25`) |
| Battery swapping scale (delivery fleets) | Battery Smart: **100M+ cumulative swaps** (`[FACT]`); SUN Mobility: major Zomato/Swiggy/Amazon/Zypp partner (`[FACT]`) | `evbusiness.in` / `meraev.com` / `sunmobility.com` (retrieved `2026-12-25`); proprietary, **non-interoperable** batteries taxed at **18% GST** (service) vs **5% GST** on fixed-battery EVs `[TBD: REQUIRES HUMAN VERIFICATION]` |
| Electricity tariff cap | Public EV supply tariff advised capped at **ACoS through March 31, 2028** (`[FACT]`) | MoP Guidelines 2024 (`powermin.gov.in`, Sept 17, 2024; state SERC adoption varies `[TBD: REQUIRES HUMAN VERIFICATION]`) |
| Unified Bharat e-Charge (UBC) pilot | 5 states incl. **Rajasthan & Delhi-NCR**, ~12 CPOs (`[FACT]`) | Pilot launched Aug 15, 2026; national rollout deferred late Nov 2026 due to low transaction completion rates (`chargedtimes.in`) |

---

## 3. Pilot Region Hypotheses (Design for All India; Never Imply Coverage)

Per `SPEC.md` §3, these are **pilot hypotheses** to test supply verification, community density, and retention — **not live coverage claims**.

| Pilot Region | Verified Context (`[FACT]`) | Strategic Hypothesis (`[ASSUMPTION / HYPOTHESIS]`) | Key Risks / Open Data Needed |
|---|---|---|---|
| **1. Jaipur** | Rajasthan's primary EV hub; reported **80–100+ public charging points** by mid-2026 (`electreefi.com` / `evcentral.co.in` — *unverified by field audit*); Rajasthan EV Policy offers up to ₹5 lakh upstream infra reimbursement (early stations) & ~20% capital support under RIPS frameworks; municipal BOT tenders faced delays | Small enough to **field-verify** a high percentage of public chargers early, establishing true accuracy trust before scaling; strong 2W/3W urban density + hotel/mall destination 4W clusters | Must verify actual live connector counts, access rules (hotel guest vs public), and tariffs via field check or authorized CPO feed (`BLK-011`) |
| **2. Kota** | Tier-2 priority city under Rajasthan expansion plans; home to student/commuter 2W demand and regional highway transit | Underserved by incumbent aggregator accuracy; tight local geography enables quick community verification loop & 2W/3W focus | Very sparse public DC fast charging — risk of low initial station count; must never imply broad coverage |
| **3. Jaipur–Kota Corridor (~NH 52)** | Links Jaipur–Tonk–Bundi–Kota; relies on highway-side expansions rather than mature NH-48 density | Classic **high-anxiety regional corridor** where knowing *exact working connector + kW + backup + freshness* creates immediate utility for Persona D (intercity) | Seasonal/weather load + charger downtime on single-gun sites; verify exact stop spacing before V1.5 routing claims |
| **4. Delhi NCR** | CAQM-cited data reports **12.94 lakh+ registered EVs** across Delhi-NCR with **~16,785 total charging points** — heavily skewed: **~14,913 in Delhi** vs much smaller share in Haryana/UP/Rajasthan NCR sub-regions (`autocarpro.in`, retrieved `2026-12-25`); also in UBC pilot | Massive demand density + severe **sub-region skew** (Gurugram/Noida/Faridabad/Alwar gaps) + huge gig-delivery **2W/3W swap vs plug-in** population (Persona C) | High competition (`eHUB`, `IONAGE`, `Statiq`, `Jio-bp`, `Bolt.Earth`); must differentiate on compatibility, freshness, and 2W/3W precision |
| **5. Rest of Rajasthan** | PM E-DRIVE bids reported for **100+ highway fast chargers** across strategic Rajasthan locations (`indiatimes.com` / `allindiaev.com`); NH-48 (Delhi–Jaipur) far more developed than inland routes | Tourism + intercity highway demand (Udaipur, Jodhpur, Ajmer, Alwar, Bikaner) makes corridor verification attractive once Jaipur–Kota playbook works | Long rural gaps; offline/3G mobile resilience mandatory (`SPEC.md` §12) |

---

## 4. Core User Problems (Validated vs Assumed)
- `[FACT]` **App & wallet fragmentation** across CPOs and mandatory prepaid wallets with stuck funds / slow refunds (`Tata`, `Statiq`, `Jio-bp`, `IONAGE`, `MyMotor`).
- `[FACT]` **Stale / inaccurate "live" availability** (remote signal drops, P2P host Wi-Fi/power outages, third-party API lag, lack of live Indian CPO feeds in PlugShare).
- `[FACT]` **Connector & access confusion** (2W/3W LECCS vs 16A vs proprietary plugs; fleet-reserved vs public slots; hotel/society gated access; swap network lock-in).
- `[FACT]` **Slow / unresponsive support** when stranded at a non-working highway gun.
- `[ASSUMPTION]` Drivers will adopt a **free, wallet-free, compatibility-first** companion app even before in-app payments exist, provided station accuracy and freshness consistently outperform alternatives. *(Testable hypothesis in Phase 12 pilot!)*

---

## 5. Regulatory & Commercial Watchlist (`[TBD: REQUIRES HUMAN VERIFICATION]`)
- **DPDP Act** consent, data minimization, export, and erasure duties for Indian users' phone numbers, locations, and uploaded photos.
- **MoP EV Guidelines (Sept 2024) & BSS Guidelines (Jan 2025):** Compliance and potential EV Yatra / UEI interoperability alignment.
- **Play Store Data Safety & Account Deletion policies** (mandatory for V1 Beta).
- **GST & RBI Payment Aggregator (PA) rules** (mandatory before any V2 payment/collection/settlement workflow — gateway API access alone does **not** authorize collecting funds on behalf of CPOs).
- **Business model hypotheses (Phase 15 only; core discovery stays free):** session commission (V2), operator partnerships, premium routing/analytics, clearly labelled sponsorships, charger referrals, fleet/OEM/white-label tools.

---

## 6. Sources Summary (Retrieved `2026-12-25`)
- Vahan retail EV registration syntheses: `autocarpro.in`, `jmkresearch.com`, `vahanbazaar.in`, `autocarindia.com` (FY2025 & FY2026 compilations).
- Government & Parliament: `powermin.gov.in` (MoP Guidelines Sept 17, 2024 & BSS Guidelines Jan 10, 2025), `pib.gov.in`, `heavyindustries.gov.in`, `beeindia.gov.in`, `sansad.in`, `mypowerexperts.com` (Lok Sabha July 2026 reply).
- State & regional: `indiatimes.com`, `allindiaev.com`, `electricvehicletalks.com`, `electreefi.com`, `evcentral.co.in`, `autocarpro.in` (CAQM Delhi-NCR report).
- Battery swapping & UBC: `evbusiness.in`, `meraev.com`, `sunmobility.com`, `chargedtimes.in`, `autogrid.shop`, `yocharge.com`.
- *Note:* Search snippets were retrieved via web search index on `2026-12-25`. Archive primary PDFs (MoP, BIS `IS 17017`, Lok Sabha reply, Vahan dashboard export) before external/investor publication.
