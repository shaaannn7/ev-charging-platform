# Maps, Geocoding & Routing Provider Evaluation (`SPEC.md` §4)

- **Date:** 2026-12-25 (IST)
- **Phase:** Phase 3 — Bootstrap
- **Decision Rule:** Keep **all** map rendering, geocoding, and routing behind an adapter interface so providers can be swapped without rewriting feature screens. Never hard-lock the domain model to a vendor `place_id` or proprietary tile cache.

## Comparison Matrix

| Criterion | Google Maps Platform (India) | Mappls (MapmyIndia) | OpenStreetMap (Self-hosted / Commercial Tile Host) |
|---|---|---|---|
| **India coverage & POI quality** | Industry-leading POI search, Hindi/English transliteration, highway geometry, live traffic (`[FACT]` widely used by EV apps incl. eHUB) | Strong indigenous India coverage, hyper-local Address Descriptors, admin boundaries (`mappls.com`) | Good urban/highway roads; **uneven rural/POI freshness** across tier-2/3 India (e.g., parts of Rajasthan) |
| **Geocoding / Search** | Best typo tolerance & landmark search in India; strict caching rules | Strong Indian address/eLoc precision (`mappls.com`) | Nominatim/Photon/Pelias self-hosted or commercial providers; weaker vernacular landmark search |
| **Routing (V1.5)** | Strong road distance, duration, traffic, elevation APIs | Road routing & fleet APIs available | OSRM/Valhalla/OpenRouteService self-hosted or hosted (zero per-call cost if self-hosted; no live India traffic without paid feed) |
| **Pricing model** | India-specific per-SKU monthly free tiers (e.g., core Essentials Dynamic/Static Maps allowances; universal flat $200 credit phased out) + graduated volume tiers per 1,000 calls (`developers.google.com/maps`) `[Verify exact current SKU sheet at Phase 12]` | **Custom enterprise / volume API quotes** via Mappls sales or AWS Marketplace (not self-serve transparent tiers) | **Open data (ODbL)**; **public `tile.openstreetmap.org` servers prohibited for commercial/heavy apps** — must self-host (Martin/Tegola/TileServer GL) or pay Stadia Maps/MapTiler |
| **Licence & caching terms** | **Strict:** Cannot bulk-download, pre-fetch, or offline-cache map tiles outside SDK rendering; limited caching of identifiers (e.g., `place_id`) | Contract-specific licensing `[TBD: REQUIRES HUMAN VERIFICATION]` | ODbL share-alike for map data edits + mandatory attribution (`© OpenStreetMap contributors`); **offline caching allowed** with self-hosted/contracted tile providers! |
| **Flutter SDK & 4–6 GB perf** | Official `google_maps_flutter` plugin (native Android SDK, smooth on hardware, needs API key & Play Services) | Official Mappls Flutter plugin (`mappls.com`) | `flutter_map` (pure Dart/Flutter tile layer; lighter on devices without Play Services; watch tile memory on 4–6 GB phones) |
| **Local dev / sandbox friction** | Requires billing account + restricted Android/API keys | Requires enterprise developer account + keys | **Zero paid key needed** when paired with a sandbox/static dev tile adapter (never hammering public `tile.openstreetmap.org` at scale!) |

## Recommendation (Proposed, Behind `MapProviderAdapter`)
1. **Local / CI / Phase 5–6 dev:** Use an **adapter-backed `DevMapStub` / OSM-compatible vector/tile adapter** (no billing account or leaked API keys required in dev/CI; zero pounding of OSMF public tiles).
2. **V1 Beta / Pilot (Phase 12):** Evaluate **Google Maps Platform (India)** *vs* **Mappls** using real Jaipur/Kota/Delhi NCR query budgets and legal review of caching terms before locking a commercial contract (`[TBD: REQUIRES HUMAN VERIFICATION]`).
3. **Navigation handoff (V1):** Launch standard Android `geo:` / `https://` navigation intents so drivers can use whichever nav app they trust (Google Maps, Mappls, etc.) at **$0 routing cost** in V1.
4. **Strict architectural safeguard:** Store canonical station lat/lng from our own verified/CPO/community records (`GEOGRAPHY(Point,4326)`), **never** derived solely from restricted vendor geocoding caches.

## Sources (Retrieved `2026-12-25`)
- Google Maps Platform billing & India pricing / TOS caching docs (`google.com` / `developers.google.com/maps`).
- Mappls APIs, Flutter SDK, and AWS Marketplace listings (`mappls.com`, `amazon.com`).
- OpenStreetMap Foundation Tile Usage Policy (`osmfoundation.org`, `openstreetmap.org`).
