# CHARGER_DATA Step 1 Report — India EV Charger Sources Audit

- **Date:** 2026-12-26 (IST)
- **Status:** **PARTIAL — OSM complete (`681` elements); Open Charge Map blocked on free API key (`HTTP 403`).**
- **Notice:** This does **not** represent all chargers in India. Never claim "all chargers". Coverage grows via verified field checks, open licensed imports, and partner agreements.
- **Skills checked (`CHARGER_DATA.md`):**
  - Found (10/11): `planning-and-task-breakdown`, `contract-first`, `source-driven-development`, `incremental-implementation`, `testing-apis`, `supply-chain-risk-auditor`, `mock-hunter`, `ui-ux-pro-max`, `systematic-debugging`, `verification-before-completion`.
  - Missing (1/11): `insecure-defaults` (also tracked as `BLK-007`).
- **Forbidden sources NOT touched:** Zero scraping of operator apps/websites, zero reverse-engineering, zero Google Maps copying, zero invented/padded records.

---

## 1. Source Fetch Status

| Source | Endpoint / Query | Status | Records | Snapshot / Error |
|---|---|---|---:|---|
| **OpenStreetMap (Overpass)** | `POST https://overpass-api.de/api/interpreter` — exact `CHARGER_DATA.md` query (`area["ISO3166-1"="IN"][admin_level=2]`, `nwr["amenity"="charging_station"]`, `out center tags;`) | `HTTP 200` (no `remark`/timeout) | **`681`** | `timestamp_osm_base: 2026-12-26T06:28:35Z` (`timestamp_areas_base: 2026-12-26T01:55:36Z`) |
| **Open Charge Map (`/v3/poi`)** | `GET https://api.openchargemap.io/v3/poi/?countrycode=IN&maxresults=1` | **`HTTP 403` (Blocked)** | `0` (not fetched) | `"You must specify an API key using the key query parameter or x-api-key header."` No `OCM`/`OPEN_CHARGE` key in `.env`. |

### Cross-Check Note (OSM)
- Rectangular India bounding box `(6.5, 68.0, 37.1, 97.5)` returned `807` elements (`749` nodes, `57` ways, `1` relation) — the extra `126` elements include neighboring countries inside the rectangle (Nepal, Sri Lanka, Pakistan, Bangladesh, Bhutan).
- Mirror `overpass.kumi.systems` was unreachable/busy during the single cross-check attempt.
- Raw JSON saved strictly in local scratch (not committed to Git).

---

## 2. OSM Totals & Classification (`681` Elements)

- **Geometry types:** `629` nodes, `51` ways, `1` relation.
- **Coordinates:** `681` valid inside India sanity bounds (`6.0–38.0°N, 68.0–98.0°E`, none `0,0`); `0` invalid.
- **Access tags:**
  - `(missing)`: `539`
  - `yes`: `107`
  - `private`: `17` *(must stay out of public plug-in results in Step 2)*
  - `customers`: `9` *(review/flag in Step 2)*
  - `no`: `3` *(exclude from public results)*
  - `permissive`: `3`
  - `unknown`: `2`
  - `permit`: `1`
- **Battery-swap signals:** `48` total elements mention swap (`charging_station:battery_swapping` present on `40`, `battery_swapping` on `1`, `name` on `13`, `operator` on `8`, `brand` on `2`, `fixme`/`note`/`description` on `4`). *(Step 2 must separate `BATTERY_SWAP` from public plug-in charging results.)*
- **Vehicle tags (where present):** `motorcar` (`yes`: 30, `no`: 9, `designated`: 4), `scooter` (`yes`: 31, `no`: 3), `motorcycle` (`yes`: 21, `no`: 1), `bicycle` (`no`: 9, `yes`: 8), `hgv` (`no`: 3).

---

## 3. Counts by Operator (OSM)

Reconciliation check: **`149` (required list via `operator`/`brand`/`network`) + `212` (other named `operator`/`brand`/`network`) + `320` (missing all three) = `681`**.

### Required Operators List (Exact Real Counts, Including `0`s)

| Operator | `operator` tag only | `operator` / `brand` / `network` | Name-only hints (not auto-assigned) |
|---|---:|---:|---:|
| **Tata Power EZ Charge** | 27 | 35 | 2 |
| **Statiq** | 3 | 8 | 0 |
| **ChargeZone** | 8 | 12 | 1 |
| **Jio-bp pulse** | 4 | 7 | 2 |
| **Bolt.Earth** | 5 | 6 | 0 |
| **Ather Grid** | 31 | 42 | 9 |
| **Kazam** | 0 | 1 | 0 |
| **Zeon** | 17 | 17 | 2 |
| **Relux** | 0 | 2 | 0 |
| **Glida** *(incl. legacy `Fortum`)* | 1 | 3 | 1 |
| **IOCL** *(incl. `INDIAN OILS`, `Indian Oil`)* | 1 | 3 | 1 |
| **BPCL** *(incl. `Bharat Petroleum`)* | 1 | 1 | 2 |
| **HPCL** *(incl. `Hindustan Petroleum`, `HP eCharge`)* | 2 | 6 | 0 |
| **Shell** | 6 | 6 | 0 |

**Dual-brand / operator conflicts (must go to review queue in Step 2, never auto-guessed):**
- `node/13314245144`: `operator="Tata power"`, `brand="Bharat Petroleum"`
- `node/14322512186`: `operator="Zeon"`, `brand="Ather Grid"`

### Other Notable Operators / Brands Found (`212` total across `132` other raw values)
Top entries (`operator` or `brand`-only fallback):
- `KSEB` / `Kerala State Electricity Board`: `23` (`10` `op=KSEB`, `6` `op=Kerala State Electricity Board`, `5` `brand=KSEB`, `2` `brand=KSEB Charging Station`/`charging station`)
- `Yuma`: `10` (`1` `op=Yuma`, `9` `brand=Yuma`)
- `Honda e:swap` / `Honda`: `14` (`8` `op=Honda e:swap`, `2` `brand=Honda e:swap`, `4` `brand=Honda`)
- `EESL` / `Energy Efficiency Services Limited (EESL)`: `10` (`2` `op=EESL`, `2` `op=Energy Efficiency Services Limited (EESL)`, `5` `brand=EESL`, `1` `brand=eesl`) *(plus 2 co-tagged `op=EESL|brand=Ather` counted under Ather Grid above)*
- `ElectriVa`: `10` (`5` `op=ElectriVa`, `4` `brand=ElectriVa`, `1` `brand=Electriva`)
- `Vida` / `Hero Vida`: `7` (`5` `brand=vida`, `1` `brand=Vida`, `1` `brand=Hero Vida`)
- `Charge Karo` / `Charj Karo`: `6` (`3` each, brand-only)
- `BESCOM`: `3`, `ChargePoint`: `3`, `Nuego`: `3`, `Tesas Products Private Limited`: `3`, `GOEC`/`GO EC`/`go ec`: `5`, `Go Ego`/`GoEgo`: `3`, `Ola`: `3` (`brand=OLA Electric`, `Ola Hypercharger`, `Ola fast charger`), `Baaz`/`BAAZ`: `3`, `Sun Mobility`: `2`, `Hyundai`: `3`, `Tesla`: `2`, `Uplug`: `2`, `Adani`: `2`, `Lectrix EV`: `2`, `Vinfast`: `2`, `Okaya`: `2`, `Bijlify`: `2`, `AB`: `3`, `veev`: `2`, `Plug Share`: `2`, plus singletons (`BMW`, `Mercedes-Benz`, `Maruti Suzuki`, `Porsche`, `Magenta`, `ChargeMOD`, `Exicom`, `CESL`, `One Delhi`, `Switch Delhi`, `BSES`, `Mahavitaran`, `PowerGrid`, `CESC`, `KPTCL`, `Battery Smart`, `Indofast Energy`, `TerraCharge`, `Blu Smart Charge`, `EVRE`, `Nayara`, `FreshBus`, `Xobolt`, `Infopark`, `ANERT & KSUM`, etc.).
*(Full raw dump kept in scratch for Step 2 alias seeding.)*

---

## 4. Counts by State (`addr:state` / `is_in:state`)

| State tag | Count |
|---|---:|
| `(missing)` | **678** (`99.6%`) |
| `TN` | 2 |
| `Andhra Pradesh` | 1 |

*(Step 2 should either keep state `null`/unverified or derive display state strictly from an approved India boundary dataset with documented provenance — never guess from raw strings.)*

---

## 5. Counts by Connector (`socket:*` Tags)

Only **`53 / 681`** (`7.8%`) elements have any `socket:*` tag:

| OSM Tag | Count | Step 2 Canonical Mapping Candidate |
|---|---:|---|
| `socket:type2_combo` | 40 | `CCS2` |
| `socket:type2` | 12 | `TYPE_2_AC` |
| `socket:chademo` | 6 | `CHADEMO` |
| `socket:type7` | 6 | *Verify mapping (likely `LECCS` — check IS standard)* |
| `socket:gb_dc` | 4 | `GB_T_DC` |
| `socket:multi` | 1 | `UNKNOWN` (keep unmapped) |
| `socket:ccs` | 1 | `UNKNOWN` or review (`CCS1` vs `CCS2` ambiguous) |
| `socket:bs546` | 1 | `UNKNOWN` or review (check Indian 15A/16A BS546 vs IS 1293) |

**Power/output tags:** `58` total `*output*` tags across `48` elements (`socket:type7:output=3.3 kW`, `socket:type2_combo:output=60`/`30 kW`, `socket:type2:output=22`, `charging_station:output=24kw`, etc.).

---

## 6. Missing Fields (`681` Elements)

| Field | Missing | % Missing | Notes |
|---|---:|---:|---|
| `addr:state` / `is_in:state` | 678 | 99.6% | Almost always absent |
| `addr:city` | 668 | 98.1% | Almost always absent |
| `power` / `*output*` | 633 | 93.0% | Display `"Power not listed"` |
| `addr:street` / `addr:full` | 631 | 92.7% | Almost always absent |
| `socket:*` | 628 | 92.2% | Keep connector compatibility `UNKNOWN` |
| `opening_hours` | 609 | 89.4% | Display `"Hours not listed"` |
| `access` | 539 | 79.1% | Unknown access ≠ guaranteed public |
| `fee` | 509 | 74.7% | Present values: `yes` (163), `no` (9); `charge` tag present on only `24` (display `"Price not available"` when absent) |
| `name` | 505 | 74.2% | Almost three-quarters unnamed |
| `capacity` | 501 | 73.6% | — |
| `operator` | 458 | 67.3% | Missing `operator`+`brand`+`network`: `320` (47.0%) — display `"Operator not listed"` |

---

## 7. Likely Duplicates (`≤ 50 m` Haversine)

- **`129` pairs** within `50 m`, involving **`157` unique elements** (`23.1%` of the dataset).
- Examples (must go to a **review queue** in Step 2 — never auto-merge uncertain matches):
  - `0.0 m`: `node/11982372933` (`One Delhi`) ↔ `node/11982458750` (`CESL`)
  - `0.0 m`: `node/12534145133` (`Honda e:swap`) ↔ `node/12534184756` (`Honda e:swap`)
  - `0.2 m`: `node/14506082206` (unnamed) ↔ `way/1318570393` (unnamed)
  - `0.6 m`: `node/13640131586` (unnamed) ↔ `node/13640131587` (`rama chandra agencies` / `statiq`)
  - `0.7 m`: `node/13314245144` (`Tata power`) ↔ `node/13639965597` (`tata power`)
  - `1.6 m`: `node/13283371329` (`zeon`) ↔ `node/14401068295` (`ather`) — *likely co-located different operators, do NOT merge!*
  - `1.7 m`: `node/13805934243` (`Uplug`) ↔ `way/1510242804` (`Uplug`) — *likely node+way duplicate of same site*

---

## 8. License & Attribution Notes

1. **OpenStreetMap (Overpass):**
   - License: **Open Database License (ODbL) 1.0** (`© OpenStreetMap contributors`).
   - Requires visible attribution and **share-alike** for derivative databases.
   - Keep OSM records in their **own separate source layer**. Combining OSM with OCM / field-verified / partner data into a single database carries share-alike implications: **`[TBD: LEGAL REVIEW]`**.
2. **Open Charge Map (`/v3/poi`):**
   - License: **Creative Commons Attribution 4.0 International (CC BY 4.0)** (`https://openchargemap.org/site/develop/api`), provided "as is".
   - Per-record `DataProvider` and `License` fields must be stored on import (each upstream provider may carry its own attribution/license notice).
   - API docs: `maxresults` defaults to `100` (must check truncation vs `compact`/`verbose` or paginate/tile by bbox/state so records are not silently dropped). Key passed via `X-API-Key` header (preferred over query param so keys never appear in access logs).
3. **Field CSV & Partner Adapters:**
   - Field CSV remains first-party data (must never be overwritten by re-imports).
   - CPO OCPI & UBC certified partner: adapter interfaces only (`BLK-008`); do not guess UBC APIs.

---

## 9. Needed Before Step 2 (Stopping Here)

1. **Open Charge Map API key:** Register a free key at `https://openchargemap.org/site/profile/applications` and share it (or add `OPEN_CHARGE_MAP_API_KEY=...` to server `.env` — never commit it to Git) so we can complete the OCM half of Step 1 and verify no `maxresults` truncation.
2. **Fresh public GitHub repo confirmation:** `gh` is logged in as `shaaannn7`. Confirm the desired repo name (e.g., `ev-charging-platform`) — we will push only after completing your approved `CHARGER_DATA.md` steps and verifying zero secrets/tokens in the diff.
3. **Approval:** Confirm whether to wait for the OCM key to finish Step 1 first, or proceed to Step 2 schema/import scaffolding with OSM ready now.
