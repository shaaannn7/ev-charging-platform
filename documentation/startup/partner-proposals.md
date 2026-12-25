# Partner Proposals Framework — `[BRAND_NAME]` (`SPEC.md` §14)

> **Status:** Draft outreach templates — **zero partnerships signed**. All commercial and legal terms marked `[TBD: REQUIRES HUMAN VERIFICATION]`.

| Partner Type | Offer From `[BRAND_NAME]` | Data / Access Needed | Integration Path | Commercial Hypothesis | Duties & Security / SLA | Termination |
|---|---|---|---|---|---|---|
| **CPOs** (Statiq, Tata, Jio-bp, ChargeZone, regional) | Qualified compatible drivers (2W/3W/4W), reduced failed detours, structured defect reports | Locations, EVSEs, connectors, power/voltage, live status, tariffs, access rules | OCPI 2.2.1 (`versions`, `credentials`, `locations`, `tariffs`) | Free V1 discovery; V2 commission/analytics `[TBD]` | Encrypted creds, rate limits, honest `UNKNOWN` fallback, no raw payload storage unless approved | 30-day written notice; creds purged immediately |
| **Aggregators** | Extra driver funnel + compatibility precision | Normalized feed + freshness timestamps | `ChargingProviderAdapter` / OCPI | Rev-share or mutual API `[TBD]` | Attribution preserved; no scraping | 30-day notice |
| **OEMs (2W/3W/4W)** | Accurate variant-level charging UX & LECCS/CCS2 discovery | Official OEM charging spec sheets (kW, voltage, adapters, restrictions) | Structured spec import (`VERIFIED` provenance) | White-label / referral `[TBD]` | Spec updates on firmware/MY changes | 30-day notice |
| **Delivery Fleets** | Plug-in vs `BATTERY_SWAP` compatibility + uptime insights | Fleet vehicle models & swap network keys | API / CSV onboarding | SaaS seat / fleet dashboard `[TBD]` | Zero driver background tracking | Monthly / 30-day |
| **RWAs / Hotels / Highway Venues** | Visibility to verified EV travellers + access clarity | Hours, parking/guest rule, socket rating, photos | Admin verified entry + field check | Free listing; referral / sponsored `[TBD]` | Labelled `CUSTOMER_ONLY`/`RESTRICTED_SOCIETY` | Immediate delist on request |
