# Phase 6 — PostGIS Geo Discovery Benchmark (`10,004` Rows)

- **Date:** 2026-12-25 (IST)
- **Database:** PostgreSQL `16.4` + PostGIS `3.4` (`postgis/postgis:16-3.4`, local Docker container on `127.0.0.1:5442`)
- **Script:** `apps/api/src/scripts/bench-geo.ts` (10,000 temporary `DEV_SEED_UNVERIFIED` rows inserted, analyzed, benchmarked, then deleted)
- **Gate (`SPEC.md` §11 Phase 6):** `EXPLAIN ANALYZE` shows GiST index scan AND 10k rows `p95 < 300 ms`.

## Raw Result
```text
Total active station rows during bench: 10004
-> Index Scan using idx_charging_stations_geo on charging_stations
     Index Cond: (location && _st_expand(..., '15000'::double precision))
     Filter: (is_active AND st_dwithin(location, ..., '15000'::double precision, true))
Planning Time: 1.248 ms
Execution Time: 28.063 ms (cold first explain)
LATENCY (50 queries @ 10k rows): p50=1.10ms p95=2.29ms p99=5.28ms usesGist=true
```

## Gate Verdict
**PASS** — GiST index `idx_charging_stations_geo` confirmed, `p95 = 2.29 ms` (target `< 300 ms`). Temporary benchmark rows cleaned up.
