# Competitor & Interoperability Analysis — India EV Charging (`[BRAND_NAME]`)

- **Date:** 2026-12-25 (IST)
- **Phase:** Phase 1 — Research & PRD
- **Scope (`SPEC.md` §3):** IONAGE, MyMotor, Statiq, Bolt.Earth, eHUB by MG, Kazam, Tata Power EZ Charge, PlugShare, Jio-bp pulse, Ather Grid, Unified Bharat e-Charge (UBC), and Government interoperability work.
- **Evidence Legend:**
  - `[FACT]` — Directly supported by dated public source retrieved on `2026-12-25` via web search index (primary deep links to be archived/verified before external publishing).
  - `[UNKNOWN]` — Not reliably verified in public sources reviewed during this pass; **not guessed**.
  - `[ASSUMPTION]` — Product/strategy inference drawn from verified facts; requires pilot validation.
  - `[TBD: REQUIRES HUMAN VERIFICATION]` — Legal, regulatory, commercial, or trademark claims requiring human/counsel verification.

---

## 1. Executive Summary Matrix

| Platform / Initiative | Archetype | Primary Vehicle Focus | Interop / Network Model | Key Verified Strength | Key Verified Gap / Weakness |
|---|---|---|---|---|---|
| **IONAGE** | Multi-network aggregator | 2W / 3W / 4W | 70–100+ aggregated networks | Single wallet, live status, upfront tariff, trip planner | Intermediary sync lag, handshake failures, wallet refund delays, OTP quirks |
| **MyMotor** | Multi-utility RTO app + EV aggregator | 4W & 2W | 30+ networks | Vehicle-aware filtering, RTO/challan/DigiLocker bundle | Charging feels secondary to RTO/challans; sync gaps; wallet refund friction; lag on budget phones |
| **Statiq** | CPO + software/aggregator | 4W primary (2W/3W secondary) | Own + OMC/partner stations | Highway/OMC footprint, slot booking, trip planner | Wallet/billing disputes, refund delays, ghost/offline units outside metros, higher DC tariffs |
| **Bolt.Earth** | IoT P2P + destination CPO | 2W / 3W / 4W AC | P2P hosts + society + public | Dense urban/society AC footprint, QR scan, kWh billing | Mostly slow AC; 4W session drops; host Wi-Fi/power outages leave app showing "online" |
| **eHUB by MG** | OEM-led aggregator | 4W primary | 50+ CPOs, 30,000+ points (claimed) | Broad partner scale, Google Maps trip planner, CarPlay/Android Auto | Occasional third-party live sync lag & session-start/wallet glitches post-updates |
| **Kazam** | Hardware-agnostic CMS + CPO/host | 2W / 3W / fleet / 4W AC | Open-chain CMS (OCPP) + hosts | Strong 2W/3W & host economics, low-capacity AC, UPI | Sparse public 4W fast DC density; intermittent start/stop UI glitches |
| **Tata Power EZ Charge** | Large CPO | 4W primary + some 2W/3W (16A) | Proprietary + OEM tie-in | Broad CCS2/AC footprint, Auto Charge, physical RFID card | App server downtime, stuck wallet funds, refund & support delays, handshake trips |
| **PlugShare** | Community discovery map | Multi-vehicle (community-tagged) | Crowd-sourced map (no native India CPO live feed) | Strong check-ins, PlugScore, road-trip planning culture | No direct live status API from major India CPOs; no payments; lagging new pins |
| **Jio-bp pulse** | Oil-major-backed CPO | 4W primary (limited 2W) | Proprietary hubs + fuel outlets | High-power DC hubs (up to 240–480 kW), BESS pilots, fuel-station amenities | App/wallet glitches, unresponsive highway guns, mid-session kW drops, slow support |
| **Ather Grid** | OEM 2W fast-charging network | 2W (LECCS) | Open-source LECCS (`IS 17017 Part 2/Sec 7`), shared with Hero Vida etc. | Standardized compact AC/DC 2W connector, growing brand sharing | Congestion/queue friction between partner & subscriber riders; transition from free to paid tariffs |
| **Unified Bharat e-Charge (UBC)** | Govt-backed DPI / Beckn layer | All participating CPOs | Open Beckn protocol via BHIM app | Zero-app-fatigue vision, UPI-native, Rajasthan & Delhi-NCR in pilot | Pilot deferred from national rollout due to low transaction completion rates (Nov 2026) |
| **Govt Interop Stack** | Policy, subsidy, registry, standards | All EVs (separate BSS guidelines) | MoP 2024 + Jan 2025 BSS + PM E-DRIVE + EV Yatra + OCPI/OCPP/UEI | Regulatory tailwind, ACoS tariff cap to Mar 2028, ₹2,000 Cr PCS outlay | Standards exist on paper; real-world data freshness, station uptime, and multi-app UX remain fragmented |

---

## 2. Detailed Competitor Profiles (All 12 Required Dimensions)

### 2.1 IONAGE
- **Sources:** `ionage.in`, Google Play Store listing, Apple App Store listing (retrieved `2026-12-25`; exact page publication dates unspecified).
- **1. Vehicle support:** `[FACT]` Aggregates 2W, 3W, and 4W chargers (AC slow/moderate to DC fast). `[UNKNOWN]` Depth of exact **variant-level** (year/trim/kW cap/adapter) compatibility logic vs basic connector selection.
- **2. Coverage:** `[FACT]` Claims 70–100+ integrated networks across India (e.g., BPCL eDrive, HP eCharge, select Jio-bp Pulse, ChargeZone, Mahindra Charge_IN, Hyundai, Gentari, regional CPOs). `[UNKNOWN]` Exact audited Rajasthan / Jaipur–Kota corridor coverage.
- **3. Discovery:** `[FACT]` Map-based multi-network discovery with connector and kW details.
- **4. Connector accuracy:** `[FACT]` Lists connector types (CCS2, Type 2, CHAdeMO, AC001/DC001) and max kW. `[UNKNOWN]` Verified error/mismatch rate or provenance display.
- **5. Live data:** `[FACT]` Displays Available, Occupied, Offline/Under Maintenance statuses. `[FACT]` Users report stale/lagging third-party status when hardware goes offline.
- **6. Access:** `[FACT]` Single-app roaming across partner networks; some networks remain partial/select.
- **7. Payments:** `[FACT]` Prepaid unified wallet ("One App, One Wallet") via UPI, cards, net banking, external wallets.
- **8. Tariffs:** `[FACT]` Displays per-kWh (or per-minute) CPO tariff before session start.
- **9. Routing:** `[FACT]` Built-in EV Trip Planner calculating stops, time, and estimated cost.
- **10. Community:** `[UNKNOWN]` Whether structured defect reporting with photo evidence/moderation exists.
- **11. User-reported weaknesses:** `[FACT]` Play Store complaints cite stuck wallet funds / slow refunds on failed sessions, CPO communication lag ("Available" in app but fails handshake), trip planner suggesting non-operational stops or ignoring queues, and OTP/login loops on updates.
- **12. Our opening:** `[ASSUMPTION]` Lead with *accuracy + freshness transparency* (never show `UNKNOWN`/stale as `AVAILABLE`), zero prepaid wallet lock-in in V1, variant-specific 2W/3W/4W compatibility, and community-verified reliability before asking users for money.

### 2.2 MyMotor (Zoop Energy Pvt Ltd)
- **Sources:** `mymotor.in`, Google Play Store listing, Apple App Store listing (retrieved `2026-12-25`; exact dates unspecified).
- **1. Vehicle support:** `[FACT]` 4W and 2W vehicle-aware model filtering (CCS2, Type 2 AC, Bharat DC-001). `[UNKNOWN]` 3W and delivery swap vs plug-in support.
- **2. Coverage:** `[FACT]` Claims 30+ charging networks (Tata Power, ChargeZone, Shell Recharge, Bolt.Earth, Statiq, Adani TotalEnergies, etc.).
- **3. Discovery:** `[FACT]` Map discovery inside a broader RTO/challan/insurance/DigiLocker utility app (*Charge MyEV*).
- **4. Connector accuracy:** `[FACT]` Filters out incompatible connectors by vehicle model. `[UNKNOWN]` Handling of adapters, portable chargers, voltage limits, or spec verification status.
- **5. Live data:** `[FACT]` Displays live available/occupied/offline status. `[FACT]` Users report missing regional/new stations and sync inaccuracies.
- **6. Access:** `[FACT]` Aggregator roaming for partner networks.
- **7. Payments:** `[FACT]` Unified in-app wallet.
- **8. Tariffs:** `[FACT]` Upfront ₹/kWh display.
- **9. Routing:** `[UNKNOWN]` Dedicated EV highway SoC-aware route planner not confirmed in reviewed listings.
- **10. Community:** `[UNKNOWN]` Structured field reporting/moderation not confirmed.
- **11. User-reported weaknesses:** `[FACT]` Charging feels secondary to RTO/challan core; regional station sync gaps; wallet refund friction requiring support follow-up; map lag/sluggish scrolling on budget Android devices (notably built in Flutter — valuable performance warning for us!).
- **12. Our opening:** `[ASSUMPTION]` EV-first focused UX (no RTO/challan clutter), lightweight AMOLED UI engineered specifically for 4–6 GB Android devices (isolated map rebuilds, clustering, pagination, caching), explicit provenance/freshness badges, and first-class 2W/3W coverage.

### 2.3 Statiq
- **Sources:** `statiq.in`, Google Play Store, Apple App Store, Reddit/Team-BHP user threads, YouTube reviews (retrieved `2026-12-25`).
- **1. Vehicle support:** `[FACT]` Primarily 4W cars/SUVs (30–180 kW DC, AC); 2W/3W secondary via slow AC/adapters.
- **2. Coverage:** `[FACT]` Thousands of chargers across hundreds of cities; partnerships with HPCL, BPCL, and Shell fuel stations.
- **3. Discovery:** `[FACT]` Map discovery, connector filters, slot reservation/pre-booking.
- **4. Connector accuracy:** `[FACT]` Shows connector specs; `[ASSUMPTION]` stronger for its own CMS than third-party sites.
- **5. Live data:** `[FACT]` Real-time availability praised on forums relative to unorganized networks, though non-metro "ghost"/offline lag still occurs.
- **6. Access:** `[FACT]` Own app + partner/aggregation footprint; public & highway OMC sites.
- **7. Payments:** `[FACT]` Prepaid wallet required in app.
- **8. Tariffs:** `[FACT]` Commercial DC tariffs perceived by some users as higher than home/municipal rates; billing discrepancy complaints exist.
- **9. Routing:** `[FACT]` Built-in road-trip route planner.
- **10. Community:** `[UNKNOWN]` Independent cross-network community verification.
- **11. User-reported weaknesses:** `[FACT]` Mandatory prepaid wallet & invoice discrepancy complaints, slow wallet-balance refunds, non-metro maintenance/uptime gaps, slow customer support when sessions fail mid-way.
- **12. Our opening:** `[ASSUMPTION]` Neutral multi-network comparison (no single-CPO bias), clear tariff breakdown/provenance, and qualitative community reliability signals alongside live status.

### 2.4 Bolt.Earth
- **Sources:** `bolt.earth`, Google Play Store, Apple App Store, Economic Times (`indiatimes.com`) (retrieved `2026-12-25`).
- **1. Vehicle support:** `[FACT]` Strong across 2W, 3W, and 4W AC destination charging (incl. 7.2 kW AC & expanding fast options).
- **2. Coverage:** `[FACT]` Thousands of urban/residential/commercial locations across hundreds of cities via P2P host model.
- **3. Discovery:** `[FACT]` Map + QR code initiation on hardware.
- **4. Connector accuracy:** `[FACT]` Connector types shown; largely AC socket/Type-2 simplicity.
- **5. Live data:** `[FACT]` Real-time status; `[FACT]` vulnerable when independent host loses Wi-Fi/power (app can still show "online").
- **6. Access:** `[FACT]` Public and semi-public/residential society P2P access (host-configured access rules).
- **7. Payments:** `[FACT]` Digital wallet; promotional/subscription packages.
- **8. Tariffs:** `[FACT]` Energy-based (kWh) pricing set dynamically by hosts/grid tariffs + service fees.
- **9. Routing:** `[UNKNOWN]` Full SoC-aware intercity highway routing not emphasized (AC destination focus).
- **10. Community:** `[FACT]` Supply-side community hosting (P2P), `[UNKNOWN]` structured consumer issue-evidence moderation.
- **11. User-reported weaknesses:** `[FACT]` 4W session drops on 7.2 kW society units, host Wi-Fi/power outage false-"online" states, mostly slow AC (not rapid highway transit).
- **12. Our opening:** `[ASSUMPTION]` Distinguish **access restrictions** (public vs gated society/host) and **freshness decay** so riders don't detour to a dead or restricted host socket.

### 2.5 eHUB by MG (JSW MG Motor India)
- **Sources:** `mgmotor.co.in`, `v3cars.com`, `indiatimes.com`, `turbocharged.in`, Google Play Store, Apple App Store (retrieved `2026-12-25`).
- **1. Vehicle support:** `[FACT]` 4W-centric (serves MG and non-MG EV owners); doorstep mobile charging pilot (e.g., Hopcharge in Delhi-NCR). `[UNKNOWN]` Depth of 2W/3W/LECCS support.
- **2. Coverage:** `[FACT]` Claims 30,000+ charging points across 1,000+ cities and 50+ CPO partners (Tata Power, Jio-bp Pulse, Adani TotalEnergies, Shell Recharge, BPCL/HPCL, ChargeZone, Zeon, Statiq, Gentari, Glida, ChargeMOD, Kazam, goEgo, etc.).
- **3. Discovery:** `[FACT]` Unified live map, nearby amenities, Android Auto & Apple CarPlay mirroring.
- **4. Connector accuracy:** `[FACT]` Multi-CPO specs listed across 7 kW AC to claimed 720 kW DC.
- **5. Live data:** `[FACT]` Live availability shown; `[FACT]` occasional third-party sync lag reported.
- **6. Access:** `[FACT]` Multi-CPO aggregator, open to non-MG cars.
- **7. Payments:** `[FACT]` Unified UPI, cards, net banking, e-wallets.
- **8. Tariffs:** `[FACT]` Session kWh/duration/cost tracking; `[UNKNOWN]` granular pre-session tariff breakdown consistency across all 50+ partners.
- **9. Routing:** `[FACT]` Google Maps-integrated smart trip planner.
- **10. Community:** `[FACT]` Crowd-sourced charger reviews & ratings.
- **11. User-reported weaknesses:** `[FACT]` Strong store ratings (~4.5–4.6 claimed in snippet; verify directly on Play/App Store before quoting externally), with occasional third-party sync delays, post-update bugs in wallet reflections, and handshake errors on older CPO hardware.
- **12. Our opening:** `[ASSUMPTION]` OEM-neutral positioning covering **2W/3W + swap vs plug-in + 4W** equally (huge segment gap — e2W + e3W represent ~87%+ of FY26 India EV registrations!), explicit freshness/provenance, and independent reliability moderation.

### 2.6 Kazam
- **Sources:** `kazam.energy`, `electreefi.com`, Google Play Store, Apple App Store (retrieved `2026-12-25`).
- **1. Vehicle support:** `[FACT]` Strong in 2W, 3W (e-rickshaws/autos), delivery fleets, and light/fleet 4W AC (historically 3.3 kW AC up to higher capacities).
- **2. Coverage:** `[FACT]` Hardware-agnostic open CMS (OCPP) + residential/commercial/fleet host stations. `[UNKNOWN]` Verified current public station count.
- **3. Discovery:** `[FACT]` Map + QR scan start/stop; host onboarding ("Build Your Own Station").
- **4. Connector accuracy:** `[UNKNOWN]` Cross-network variant compatibility rules outside Kazam CMS.
- **5. Live data:** `[FACT]` Real-time availability on CMS-connected units.
- **6. Access:** `[FACT]` Mix of public, residential society, and fleet depot stations.
- **7. Payments:** `[FACT]` UPI, PhonePe, cards, net banking, wallet.
- **8. Tariffs:** `[FACT]` Host-configurable electricity pricing.
- **9. Routing:** `[UNKNOWN]` Intercity SoC routing not highlighted.
- **10. Community:** `[UNKNOWN]` Public crowd-moderation of third-party stations.
- **11. User-reported weaknesses:** `[FACT]` Intermittent session start failures, delayed stop-charging UI updates after app updates, sparse public 4W fast DC network outside hubs.
- **12. Our opening:** `[ASSUMPTION]` Potential **CPO/CMS integration partner** rather than pure rival — aggregate Kazam-hosted 2W/3W/4W points alongside DC fast networks inside a unified compatibility engine.

### 2.7 Tata Power EZ Charge
- **Sources:** Google Play Store, Apple App Store, `team-bhp.com`, `carandbike.com`, Reddit (retrieved `2026-12-25`).
- **1. Vehicle support:** `[FACT]` Predominantly 4W (CCS2 DC, Type-2 AC); some 2W/3W support via 16A/Bharat sockets.
- **2. Coverage:** `[FACT]` One of India's most widespread public & highway EV networks. `[UNKNOWN]` Exact live operational count as of Dec 2026 (avoid quoting stale figures).
- **3. Discovery:** `[FACT]` App map, connector filter, Auto Charge (compatible vehicles), trip planner.
- **4. Connector accuracy:** `[FACT]` Standard CCS2/Type-2/16A listings; occasional vehicle-software handshake failures.
- **5. Live data:** `[FACT]` Live status inside app, affected by server downtime/network dead zones.
- **6. Access:** `[FACT]` Own app + **physical RFID card/tag** (popular in low-signal basements/highways).
- **7. Payments:** `[FACT]` Prepaid EZ Charge wallet (strong user friction point).
- **8. Tariffs:** `[FACT]` Users report high DC hub tariffs and surprise tax/service/idle-fee perceptions.
- **9. Routing:** `[FACT]` Built-in trip planner.
- **10. Community:** `[UNKNOWN]` Structured third-party issue moderation.
- **11. User-reported weaknesses:** `[FACT]` Server downtime, handshake failures ("initiating" then fails / older 30–60 kW overheating/trips), stuck wallet top-ups, slow refunds, unresponsive support during emergencies.
- **12. Our opening:** `[ASSUMPTION]` Surface *observed* connector/access nuances (e.g., basement signal / RFID recommended, community-reported trip/overheating notes) and clear tax/idle-fee tariff components where source data supplies them.

### 2.8 PlugShare
- **Sources:** `plugshare.com`, `thecore.in`, `ev-tips.com`, `team-bhp.com`, Reddit (retrieved `2026-12-25`).
- **1. Vehicle support:** `[FACT]` Multi-vehicle global catalog & community-tagged plugs. `[UNKNOWN]` Accuracy of India-specific 2W/3W variants (LECCS, Bharat AC/DC, 16A, proprietary OEM).
- **2. Coverage:** `[FACT]` Broad India crowd-mapped directory; newly commissioned highway chargers can lag until users pin them.
- **3. Discovery:** `[FACT]` Strong route-skeleton map & historical check-ins.
- **4. Connector accuracy:** `[FACT]` Relies heavily on community accuracy; catches ICEing and broken plugs.
- **5. Live data:** `[FACT]` **No direct real-time API feed from major Indian CPOs**; live status depends on manual user check-ins.
- **6. Access:** `[FACT]` Directory only — users must switch to CPO apps (Tata, Statiq, etc.) to verify live status & charge.
- **7. Payments:** `[FACT]` *Pay with PlugShare* largely inactive/unsupported in India.
- **8. Tariffs:** `[FACT]` Often outdated or user-comment-only in India.
- **9. Routing:** `[FACT]` Route-planning map widely used alongside CPO apps.
- **10. Community:** `[FACT]` Gold standard for check-in culture and PlugScore reliability in India.
- **11. User-reported weaknesses:** `[FACT]` Forces "app-switching" (PlugShare → CPO app), no live Indian CPO feeds, no native payment, lagging new stations, sparse highway amenity details.
- **12. Our opening:** `[ASSUMPTION]` Combine PlugShare-grade **community verification & evidence** with **live OCPI/provider feeds + India-first 2W/3W/4W compatibility + structured tariffs** — eliminating the PlugShare-to-CPO-app double check, while keeping reliability qualitative in V1 until statistically validated.

### 2.9 Jio-bp pulse
- **Sources:** `jiobp.com`, Google Play Store, `team-bhp.com`, Reddit, YouTube (retrieved `2026-12-25`).
- **1. Vehicle support:** `[FACT]` 4W CCS2/Type-2/GB/T primary; limited/mixed 2W public usability depending on onboard charger & connector.
- **2. Coverage:** `[FACT]` Scaling rapidly across fuel outlets and large metro hubs (e.g., Marathahalli, Bengaluru); Battery Energy Storage System (BESS) backed highway pilots (e.g., NH-44); chargers up to 240–480 kW DC.
- **3. Discovery:** `[FACT]` Jio-bp pulse Charge app with connector filter and live availability.
- **4. Connector accuracy:** `[FACT]` Multi-connector filters including CCS2, GB/T, Type 2.
- **5. Live data:** `[FACT]` Live status in app; highway travelers still encounter unresponsive guns.
- **6. Access:** `[FACT]` Public slots plus large fleet-reserved allocations inside major hubs.
- **7. Payments:** `[FACT]` Mandatory app with wallet top-up, UPI, credit cards.
- **8. Tariffs:** `[FACT]` Transaction history in app; `[UNKNOWN]` standardized public tariff card comparison across cities.
- **9. Routing:** `[UNKNOWN]` Cross-network highway routing not highlighted.
- **10. Community:** `[UNKNOWN]` Public crowd-verification/evidence.
- **11. User-reported weaknesses:** `[FACT]` Wallet top-up deduction glitches, freezing start/stop controls, unresponsive highway guns, mid-session kW drops (thermal throttling or unit faults), slow night-time support.
- **12. Our opening:** `[ASSUMPTION]` Clearly separate **fleet-reserved vs public slots** (`charging_access_restrictions`), track freshness & user-reported speed/fault issues, and surface amenities (restrooms/food at fuel outlets).

### 2.10 Ather Grid (Ather Energy)
- **Sources:** `atherenergy.com`, `heromotocorp.com`, `vidaworld.com`, `indiatimes.com`, `evelectree.com` (retrieved `2026-12-25`).
- **1. Vehicle support:** `[FACT]` 2W light EVs using open-source **LECCS** (`IS 17017 Part 2 / Section 7`), interoperable with Hero MotoCorp **Vida** and other LECCS adopters.
- **2. Coverage:** `[FACT]` One of India's prominent 2W fast-charging networks across urban hubs. `[UNKNOWN]` Exact Dec 2026 count across Jaipur/Kota.
- **3. Discovery:** `[FACT]` Ather App and My VIDA App show compatible stations, live availability, and navigation.
- **4. Connector accuracy:** `[FACT]` High within LECCS ecosystem (`IS 17017 Part 2/Sec 7` + `Part 31` comms).
- **5. Live data:** `[FACT]` Real-time availability in OEM apps.
- **6. Access:** `[FACT]` Cross-brand LECCS access (Ather, Vida, adopters); historically subsidized/free promo windows created congestion friction.
- **7. Payments:** `[FACT]` Transitioning from introductory free periods to pay-per-use tariffs via OEM apps.
- **8. Tariffs:** `[FACT]` App reviews highlight demand for transparent standardized cross-brand pricing & anti-hogging rules.
- **9. Routing:** `[UNKNOWN]` Cross-network (non-LECCS / 16A fallback) multi-brand routing.
- **10. Community:** `[FACT]` Active Ather Community forum; `[UNKNOWN]` in-app cross-brand moderation.
- **11. User-reported weaknesses:** `[FACT]` Congestion between partner brands (e.g., Vida free-period users occupying Ather Grid), tariff transition friction, single-standard scope.
- **12. Our opening:** `[ASSUMPTION]` Show LECCS interoperability **plus** fallback AC 16A / portable charger options and clearly flag **peak congestion / access conditions** so 2W riders never get caught behind a blocked bay.

### 2.11 Unified Bharat e-Charge (UBC)
- **Sources:** `chargedtimes.in`, `autogrid.shop`, `yocharge.com`, `bolt.earth`, `reluxelectric.com`, `zenergize.in` (retrieved `2026-12-25`).
- **1. Vehicle support:** `[FACT]` Protocol-level layer supporting participating CPOs (all EV types exposed by CPOs).
- **2. Coverage / Timeline:** `[FACT]` Unveiled **May 12, 2026** (Ministry of Heavy Industries, BHEL, NPCI BHIM Services Ltd — NBSL) using open **Beckn protocol**. Pilot launched **August 15, 2026** across 5 regions/states: **Maharashtra, Karnataka, Delhi-NCR, Haryana, and Rajasthan** via the **BHIM app** with ~12 CPOs.
- **3. Discovery:** `[FACT]` BHIM app queries multiple CPO backends simultaneously over Beckn.
- **4. Connector accuracy:** `[UNKNOWN]` Depth of vehicle-variant compatibility checks inside BHIM UX.
- **5. Live data:** `[FACT]` Designed for live CPO availability over Beckn.
- **6. Access:** `[FACT]` Open network (UPI-native, no proprietary app download required per CPO).
- **7. Payments:** `[FACT]` Native UPI pre-authorization / micro-settlements / refunds in pilot.
- **8. Tariffs:** `[FACT]` Aims to expose transparent tariffs prior to session start.
- **9. Routing:** `[UNKNOWN]` SoC-aware EV route planning not confirmed in pilot reporting.
- **10. Community:** `[UNKNOWN]` Community check-in/evidence moderation.
- **11. User-reported weaknesses / Status:** `[FACT]` As of **late November 2026**, Ministry of Heavy Industries reported **low transaction completion rates during pilot testing**; nationwide rollout was temporarily deferred with no fixed national launch date.
- **12. Our opening:** `[ASSUMPTION]` **Treat UBC/UEI as a strategic future adapter, not a dependency!** Pilot inclusion of **Rajasthan & Delhi-NCR** confirms strong regional policy momentum. Users still need a reliable, dedicated EV-first discovery & compatibility product that handles stale data, 2W/3W nuances, and community verification cleanly today — without failing on premature payment orchestration.

### 2.12 Government Interoperability Work (MoP, PM E-DRIVE, BEE EV Yatra, BIS)
- **Sources:** `powermin.gov.in`, `pib.gov.in`, `heavyindustries.gov.in`, `beeindia.gov.in`, `sansad.in`, `legal500.com`, `vidaworld.com`, `ueialliance.org` (retrieved `2026-12-25`).
- **Key Verified Facts:**
  - **MoP EV Charging Guidelines 2024** (issued **Sept 17, 2024**): Supersedes 2018 guidelines; EV charging remains **de-licensed**; DISCOM connection timelines (3–90 days); LT connections up to 150 kW; single-part EV supply tariff advised capped at **Average Cost of Supply (ACoS)** until **March 31, 2028**; solar-hour charging (9 AM–4 PM) promoted; strongly encourages open protocols (**OCPP**, **OCPI**, **UEI**).
  - **MoP Battery Swapping & Charging Stations Guidelines** (issued **Jan 10, 2025**, F.No. 12/2/2018-EV): Formally recognizes **Battery Swapping Stations (BSS)**, **Battery Charging Stations (BCS)**, and **Battery-as-a-Service (BaaS)**; allows existing power connections; mandates BIS/CEA safety compliance; extends key 2024 tariff/land provisions.
  - **PM E-DRIVE Scheme** (operationalized late 2024): Allocates **₹2,000 crore** for public EV charging infrastructure (EV PCS), targeting roughly **72,000** public charging stations across cities, 50 highway corridors, OMCs, and govt premises (up to 80% upstream infra support noted for eligible public swapping/charging categories).
  - **BEE EV Yatra Portal & App:** National public charging registry operated by the Bureau of Energy Efficiency (central nodal agency under MoP).
  - **BIS LECCS Standard:** `IS 17017 (Part 2 / Section 7)` defines Type 7 (LECCS) combined AC/DC connectors for light EVs; `IS 17017 (Part 31)` covers digital communication protocols. `[TBD: Verify exact edition/year directly on BIS portal before Phase 4 DB lock.]`
- **Vehicle support / Discovery / Community / Routing:** `[FACT]` Policy & registry layer — EV Yatra provides public mapping, but `[ASSUMPTION]` lacks deep variant-level compatibility UX, rich community moderation, and high-trust freshness decay indicators required by drivers.
- **Our opening:** Align data models cleanly with **OCPI 2.2.1** (V1), design adapter boundaries ready for **UEI/Beckn** (future), model **`BATTERY_SWAP` separately from plug connectors** (aligned to Jan 2025 MoP BSS guidelines), and cite official standards transparently.

---

## 3. Strategic Synthesis: Where `[BRAND_NAME]` Can Win (Hypotheses)
1. **No single app owns accuracy + provenance + freshness for ALL of 2W, 3W, and 4W.** `eHUB`/`Statiq`/`Jio-bp`/`Tata` lean 4W; `Ather` leans LECCS 2W; `Bolt.Earth`/`Kazam` lean AC destination/fleet; `PlugShare` lacks live Indian CPO feeds; `MyMotor` dilutes focus with RTO/challans.
2. **Every aggregator/CPO suffers the same #1 complaint: wallet lock-in & failed-session refunds + "ghost/stale" status.** Keeping **V1 discovery free and wallet-free** directly avoids the industry's largest trust-killer while building habit and verification density.
3. **2W/3W is ~87% of India EV volume (FY26)** yet drastically underserved in compatibility-checked, multi-network discovery apps.
4. **Honest handling of `UNKNOWN` & `CONDITIONAL`** (portable chargers, adapters, gated society access, fleet-only slots, swap vs plug-in) creates real safety/reliability differentiation over "show everything green" maps.
5. **UBC's Nov 2026 testing pause** proves interoperability protocols alone don't deliver driver trust — **data hygiene, UX precision, and human/community verification loops** remain the durable moat.
