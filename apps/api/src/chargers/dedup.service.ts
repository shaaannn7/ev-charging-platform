import { Pool } from 'pg';

export interface DedupCandidateInput {
  stationId: string;
  radiusMeters?: number;
}

/**
 * Multi-signal station deduplication scanner (SPEC.md §6).
 * Uses PostGIS ST_DWithin + pg_trgm name similarity + operator match.
 * Non-negotiable invariant: NEVER auto-merges uncertain matches — always queues
 * them into station_merge_candidates with status = 'PENDING' for admin review.
 */
export async function scanAndQueueMergeCandidates(
  pool: Pool,
  radiusMeters = 150,
): Promise<{ queued: number }> {
  const res = await pool.query<{ id: string }>(
    `INSERT INTO station_merge_candidates (station_a_id, station_b_id, distance_meters, signals_json, status)
     SELECT
       a.id,
       b.id,
       ST_Distance(a.location, b.location) AS dist_m,
       jsonb_build_object(
         'distanceMeters', ROUND(ST_Distance(a.location, b.location)::numeric, 1),
         'nameSimilarity', ROUND(similarity(a.name, b.name)::numeric, 3),
         'sameOperator', (a.operator_id IS NOT NULL AND a.operator_id = b.operator_id),
         'sameCity', (lower(a.city) = lower(b.city)),
         'sameServiceType', (a.service_type = b.service_type)
       ),
       'PENDING'
     FROM charging_stations a
     JOIN charging_stations b
       ON a.id < b.id
      AND a.deleted_at IS NULL
      AND b.deleted_at IS NULL
      AND ST_DWithin(a.location, b.location, $1::double precision)
     WHERE NOT EXISTS (
       SELECT 1 FROM station_merge_candidates mc
       WHERE (mc.station_a_id = a.id AND mc.station_b_id = b.id)
          OR (mc.station_a_id = b.id AND mc.station_b_id = a.id)
     )
     AND (
       similarity(a.name, b.name) >= 0.35
       OR (a.operator_id IS NOT NULL AND a.operator_id = b.operator_id)
       OR ST_Distance(a.location, b.location) <= 50
     )
     RETURNING id`,
    [radiusMeters],
  );
  return { queued: res.rowCount ?? 0 };
}
