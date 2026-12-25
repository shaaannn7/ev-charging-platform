import type { FreshnessStatus } from '@evplatform/shared-types';

/**
 * Computes freshness classification per SPEC.md §6:
 *  - LIVE: <= 5 min (or provider-specific threshold)
 *  - RECENTLY_UPDATED: <= 60 min
 *  - OUTDATED: > 60 min
 *  - USER_REPORTED / UNVERIFIED preserved when no provider timestamp exists
 */
export function computeFreshnessStatus(params: {
  sourceTimestamp: Date | null;
  now?: Date;
  liveThresholdMinutes?: number;
  isUserReported?: boolean;
}): FreshnessStatus {
  if (!params.sourceTimestamp) {
    return params.isUserReported ? 'USER_REPORTED' : 'UNVERIFIED';
  }
  const now = params.now ?? new Date();
  const ageMinutes = (now.getTime() - params.sourceTimestamp.getTime()) / 60_000;
  const liveLimit = params.liveThresholdMinutes ?? 5;
  if (ageMinutes <= liveLimit) return 'LIVE';
  if (ageMinutes <= 60) return 'RECENTLY_UPDATED';
  return 'OUTDATED';
}
