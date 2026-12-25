import { Pool } from 'pg';

const BENCH_TAG = 'BENCH_TEMP_10K_REMOVE_ME';

async function runBenchmark() {
  const url = process.env.DATABASE_URL;
  if (!url) throw new Error('DATABASE_URL required');
  const pool = new Pool({ connectionString: url });

  try {
    // Clean any stray previous run
    await pool.query(`DELETE FROM charging_stations WHERE source_name = $1`, [BENCH_TAG]);

    console.log('Inserting 10,000 synthetic DEV_SEED_UNVERIFIED benchmark rows across India...');
    await pool.query(
      `INSERT INTO charging_stations (
         name, address, city, state, latitude, longitude, location,
         service_type, access_type, source_type, source_name, freshness_status
       )
       SELECT
         'BENCH_ST_' || g,
         'Synthetic Geo Bench Row ' || g,
         CASE WHEN g % 3 = 0 THEN 'Jaipur' WHEN g % 3 = 1 THEN 'Kota' ELSE 'New Delhi' END,
         CASE WHEN g % 3 = 2 THEN 'Delhi' ELSE 'Rajasthan' END,
         (24.5 + (g % 500) * 0.01)::double precision,
         (74.0 + ((g / 500)::int % 400) * 0.01)::double precision,
         ST_SetSRID(
           ST_MakePoint(
             (74.0 + ((g / 500)::int % 400) * 0.01)::double precision,
             (24.5 + (g % 500) * 0.01)::double precision
           ),
           4326
         )::geography,
         'PLUG_IN',
         'PUBLIC',
         'DEV_SEED_UNVERIFIED',
         $1,
         'UNVERIFIED'
       FROM generate_series(1, 10000) AS g`,
      [BENCH_TAG],
    );

    await pool.query('ANALYZE charging_stations;');

    const countRes = await pool.query<{ cnt: string }>('SELECT COUNT(*)::text AS cnt FROM charging_stations WHERE deleted_at IS NULL');
    console.log(`Total active station rows during bench: ${countRes.rows[0]!.cnt}`);

    const geoSql = `
      SELECT id, name, ST_Distance(location, ST_SetSRID(ST_MakePoint($1::double precision, $2::double precision), 4326)::geography) AS dist_m
      FROM charging_stations
      WHERE deleted_at IS NULL
        AND is_active = true
        AND ST_DWithin(location, ST_SetSRID(ST_MakePoint($1::double precision, $2::double precision), 4326)::geography, $3::double precision)
      ORDER BY dist_m ASC
      LIMIT 20
    `;

    // EXPLAIN (ANALYZE, BUFFERS) proof
    const explainRes = await pool.query<{ 'QUERY PLAN': string }>(
      `EXPLAIN (ANALYZE, BUFFERS) ${geoSql}`,
      [75.7873, 26.9124, 15000],
    );
    const planText = explainRes.rows.map((r) => r['QUERY PLAN']).join('\n');
    console.log('=== EXPLAIN ANALYZE ===');
    console.log(planText);

    const usesGist = /idx_charging_stations_geo|Index Scan/i.test(planText);

    // Timed 50-iteration p50/p95/p99
    const times: number[] = [];
    for (let i = 0; i < 50; i++) {
      const lng = 74.5 + (i % 10) * 0.25;
      const lat = 25.0 + Math.floor(i / 10) * 0.5;
      const t0 = performance.now();
      await pool.query(geoSql, [lng, lat, 15000]);
      times.push(performance.now() - t0);
    }
    times.sort((a, b) => a - b);
    const p50 = times[Math.floor(times.length * 0.5)]!;
    const p95 = times[Math.floor(times.length * 0.95)]!;
    const p99 = times[Math.floor(times.length * 0.99)]!;
    console.log(`=== LATENCY (50 queries @ 10k rows) === p50=${p50.toFixed(2)}ms p95=${p95.toFixed(2)}ms p99=${p99.toFixed(2)}ms usesGist=${usesGist}`);

    if (!usesGist) {
      throw new Error('FAIL: EXPLAIN ANALYZE did not use GiST index scan!');
    }
    if (p95 >= 300) {
      throw new Error(`FAIL: Geo p95 ${p95.toFixed(2)}ms >= 300ms target!`);
    }
  } finally {
    await pool.query(`DELETE FROM charging_stations WHERE source_name = $1`, [BENCH_TAG]);
    await pool.query('ANALYZE charging_stations;');
    await pool.end();
    console.log('Cleaned up 10,000 temporary benchmark rows.');
  }
}

void runBenchmark().catch((err) => {
  console.error(err);
  process.exit(1);
});
