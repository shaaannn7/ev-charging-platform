import { Queue } from 'bullmq';
import type { Pool } from 'pg';
import type { ChargingProviderAdapter } from '@evplatform/shared-types';
import { scanAndQueueMergeCandidates } from '../chargers/dedup.service.js';
import { computeFreshnessStatus } from '../community/freshness.js';

export const SYNC_QUEUE_NAMES = [
  'provider-discovery',
  'provider-details',
  'provider-tariffs',
  'provider-availability',
  'provider-health',
  'station-dedup',
  'freshness-decay',
] as const;

export type SyncJobType = (typeof SYNC_QUEUE_NAMES)[number];

export function createSyncQueues(redisUrl: string): Record<SyncJobType, Queue> {
  const connection = { url: redisUrl };
  return Object.fromEntries(
    SYNC_QUEUE_NAMES.map((name) => [name, new Queue(name, { connection })]),
  ) as Record<SyncJobType, Queue>;
}

/**
 * Executes a single provider discovery sync into canonical tables with full logging
 * into provider_sync_logs + provider_health (SPEC.md §6).
 * Uncertain dedup matches are queued in station_merge_candidates (NEVER auto-merged).
 */
export async function syncProviderLocations(
  pool: Pool,
  operatorId: string,
  adapter: ChargingProviderAdapter,
): Promise<{ received: number; processed: number; rejected: number; dedupQueued: number }> {
  const logRes = await pool.query<{ id: string }>(
    `INSERT INTO provider_sync_logs (operator_id, job_type, status)
     VALUES ($1, 'provider-discovery', 'RUNNING') RETURNING id`,
    [operatorId],
  );
  const logId = logRes.rows[0]!.id;

  let received = 0;
  let processed = 0;
  let rejected = 0;
  let errorSummary: string | null = null;

  try {
    const page = await adapter.getLocations();
    received = page.items.length;

    for (const loc of page.items) {
      if (
        loc.latitude === 0 && loc.longitude === 0 ||
        loc.latitude < 6.0 || loc.latitude > 38.0 ||
        loc.longitude < 67.5 || loc.longitude > 98.0
      ) {
        rejected++;
        await pool.query(
          `INSERT INTO data_quality_events (operator_id, event_type, severity, details_json)
           VALUES ($1, 'INVALID_COORDINATES', 'ERROR', $2::jsonb)`,
          [operatorId, JSON.stringify({ externalId: loc.externalId })],
        );
        continue;
      }

      const fresh = computeFreshnessStatus({
        sourceTimestamp: loc.lastUpdatedAt ? new Date(loc.lastUpdatedAt) : null,
      });

      const plRes = await pool.query<{ id: string }>(
        `INSERT INTO provider_locations (
          provider_id, external_id, name, address, city, latitude, longitude, location,
          source_type, source_name, last_synced_at, freshness_status
        ) VALUES (
          $1, $2, $3, $4, $5, $6, $7,
          ST_SetSRID(ST_MakePoint($7, $6), 4326)::geography,
          $8::data_source_type, $9, now(), $10::freshness_status
        )
        ON CONFLICT (provider_id, external_id) DO UPDATE SET
          name = EXCLUDED.name,
          last_synced_at = now(),
          freshness_status = EXCLUDED.freshness_status,
          updated_at = now()
        RETURNING id`,
        [operatorId, loc.externalId, loc.name, loc.address, loc.city, loc.latitude, loc.longitude, loc.sourceType, loc.sourceName, fresh],
      );

      const mapped = await pool.query<{ station_id: string }>(
        `SELECT station_id FROM station_provider_mappings WHERE provider_location_id = $1`,
        [plRes.rows[0]!.id],
      );
      if (!mapped.rowCount) {
        const stRes = await pool.query<{ id: string }>(
          `INSERT INTO charging_stations (
            operator_id, name, address, city, state, latitude, longitude, location,
            service_type, access_type, source_type, source_name, freshness_status
          ) VALUES (
            $1, $2, $3, $4, $5, $6, $7,
            ST_SetSRID(ST_MakePoint($7, $6), 4326)::geography,
            $8::charging_service_type, $9::access_type, $10::data_source_type, $11, $12::freshness_status
          ) RETURNING id`,
          [operatorId, loc.name, loc.address, loc.city, loc.state ?? null, loc.latitude, loc.longitude, loc.serviceType, loc.accessType, loc.sourceType, loc.sourceName, fresh],
        );
        await pool.query(
          `INSERT INTO station_provider_mappings (station_id, provider_location_id, confidence)
           VALUES ($1, $2, 'EXACT')`,
          [stRes.rows[0]!.id, plRes.rows[0]!.id],
        );
      }
      processed++;
    }

    const dedup = await scanAndQueueMergeCandidates(pool, 150);
    await pool.query(
      `UPDATE provider_sync_logs
       SET finished_at = now(), records_received = $2, records_processed = $3,
           records_rejected = $4, status = $5
       WHERE id = $1`,
      [logId, received, processed, rejected, rejected > 0 ? 'PARTIAL' : 'SUCCEEDED'],
    );
    await pool.query(
      `INSERT INTO provider_health (operator_id, circuit_state, consecutive_failures, last_success_at, updated_at)
       VALUES ($1, 'CLOSED', 0, now(), now())
       ON CONFLICT (operator_id) DO UPDATE SET
         circuit_state = 'CLOSED', consecutive_failures = 0, last_success_at = now(), updated_at = now()`,
      [operatorId],
    );
    return { received, processed, rejected, dedupQueued: dedup.queued };
  } catch (err) {
    errorSummary = err instanceof Error ? err.message.slice(0, 300) : 'SYNC_FAILED';
    await pool.query(
      `UPDATE provider_sync_logs SET finished_at = now(), status = 'FAILED', error_summary = $2 WHERE id = $1`,
      [logId, errorSummary],
    );
    await pool.query(
      `INSERT INTO provider_health (operator_id, circuit_state, consecutive_failures, last_failure_at, last_error_summary, updated_at)
       VALUES ($1, 'OPEN', 1, now(), $2, now())
       ON CONFLICT (operator_id) DO UPDATE SET
         consecutive_failures = provider_health.consecutive_failures + 1,
         last_failure_at = now(),
         last_error_summary = $2,
         updated_at = now()`,
      [operatorId, errorSummary],
    );
    throw err;
  }
}
