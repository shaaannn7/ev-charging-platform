export interface RouteCandidateCharger {
  stationId: string;
  name: string;
  kmFromOrigin: number;
  compatibleMaxKw: number; // 0 or negative = incompatible (never selected!)
  tariffPerKwhInr: number | null;
  freshnessStatus: string;
}

export interface RoutePlanRequest {
  originLabel: string;
  destinationLabel: string;
  distanceKm: number;
  usableKwh: number;
  startSocPct: number;
  minBufferSocPct: number;
  arrivalSocPct: number;
  whPerKm: number;
  elevationGainM?: number;
  candidates: RouteCandidateCharger[];
}

export interface PlannedStop {
  stationId: string;
  name: string;
  kmFromOrigin: number;
  arrivalSocPct: number;
  targetDepartureSocPct: number;
  energyAddedKwh: number;
  estimatedMinutes: number;
  estimatedCostInr: number | null;
  freshnessStatus: string;
  isEstimate: true;
}

export interface RoutePlanResult {
  originLabel: string;
  destinationLabel: string;
  distanceKm: number;
  estimatedTotalEnergyKwh: number;
  estimatedStops: PlannedStop[];
  estimatedArrivalSocPct: number;
  estimatedTotalChargeMinutes: number;
  estimatedTotalCostInr: number | null;
  isEstimate: true;
  disclaimer: string;
}

/**
 * Pure V1.5 route planning engine (SPEC.md §10).
 * Every numeric output is explicitly labelled isEstimate: true.
 * Never selects incompatible chargers (compatibleMaxKw <= 0).
 */
export function planEvRoute(req: RoutePlanRequest): RoutePlanResult {
  if (req.distanceKm <= 0 || req.usableKwh <= 0 || req.whPerKm <= 0) {
    throw new Error('INVALID_ROUTE_INPUT');
  }
  if (req.startSocPct < 0 || req.startSocPct > 100 || req.arrivalSocPct < 0 || req.arrivalSocPct > 100) {
    throw new Error('INVALID_SOC_RANGE');
  }

  // Rough physics-based elevation penalty (~0.004 kWh per meter climbed, conservative)
  const elevationPenaltyKwh = req.elevationGainM && req.elevationGainM > 0 ? req.elevationGainM * 0.004 : 0;
  const totalEnergyKwh = (req.distanceKm * req.whPerKm) / 1000 + elevationPenaltyKwh;
  const effectiveWhPerKm = (totalEnergyKwh * 1000) / req.distanceKm;

  const usable = req.candidates
    .filter((c) => c.compatibleMaxKw > 0 && c.kmFromOrigin > 0 && c.kmFromOrigin < req.distanceKm)
    .sort((a, b) => a.kmFromOrigin - b.kmFromOrigin);

  const stops: PlannedStop[] = [];
  let currentKm = 0;
  let currentKwh = (req.startSocPct / 100) * req.usableKwh;
  const minBufferKwh = (req.minBufferSocPct / 100) * req.usableKwh;
  const targetArrKwh = (req.arrivalSocPct / 100) * req.usableKwh;

  while (true) {
    const remainingKm = req.distanceKm - currentKm;
    const neededForDest = (remainingKm * effectiveWhPerKm) / 1000;
    if (currentKwh - neededForDest >= targetArrKwh) {
      currentKwh -= neededForDest;
      break;
    }

    const maxReachKm = currentKm + Math.max(0, ((currentKwh - minBufferKwh) * 1000) / effectiveWhPerKm);
    const reachable = usable.filter((c) => c.kmFromOrigin > currentKm && c.kmFromOrigin <= maxReachKm);
    if (reachable.length === 0) {
      throw new Error('NO_COMPATIBLE_CHARGER_IN_RANGE');
    }

    // Prefer furthest reachable compatible station to minimize stops
    const chosen = reachable[reachable.length - 1]!;
    const legEnergy = ((chosen.kmFromOrigin - currentKm) * effectiveWhPerKm) / 1000;
    const arrivalKwh = currentKwh - legEnergy;
    const remainingAfterStop = req.distanceKm - chosen.kmFromOrigin;
    const neededAfterStop = (remainingAfterStop * effectiveWhPerKm) / 1000 + targetArrKwh;
    const targetDepKwh = Math.min(req.usableKwh * 0.85, Math.max(neededAfterStop, arrivalKwh + req.usableKwh * 0.2));
    const energyAddedKwh = Math.max(0, targetDepKwh - arrivalKwh);
    const avgKw = Math.max(1, chosen.compatibleMaxKw * 0.85); // taper allowance
    const estimatedMinutes = Math.ceil((energyAddedKwh / avgKw) * 60);
    const estimatedCostInr =
      chosen.tariffPerKwhInr !== null ? Math.round(energyAddedKwh * chosen.tariffPerKwhInr * 100) / 100 : null;

    stops.push({
      stationId: chosen.stationId,
      name: chosen.name,
      kmFromOrigin: chosen.kmFromOrigin,
      arrivalSocPct: Math.round((arrivalKwh / req.usableKwh) * 100),
      targetDepartureSocPct: Math.round((targetDepKwh / req.usableKwh) * 100),
      energyAddedKwh: Math.round(energyAddedKwh * 100) / 100,
      estimatedMinutes,
      estimatedCostInr,
      freshnessStatus: chosen.freshnessStatus,
      isEstimate: true,
    });

    currentKm = chosen.kmFromOrigin;
    currentKwh = targetDepKwh;
  }

  const allHavePrice = stops.every((s) => s.estimatedCostInr !== null);
  return {
    originLabel: req.originLabel,
    destinationLabel: req.destinationLabel,
    distanceKm: req.distanceKm,
    estimatedTotalEnergyKwh: Math.round(totalEnergyKwh * 100) / 100,
    estimatedStops: stops,
    estimatedArrivalSocPct: Math.round((currentKwh / req.usableKwh) * 100),
    estimatedTotalChargeMinutes: stops.reduce((s, x) => s + x.estimatedMinutes, 0),
    estimatedTotalCostInr: allHavePrice
      ? Math.round(stops.reduce((s, x) => s + (x.estimatedCostInr ?? 0), 0) * 100) / 100
      : null,
    isEstimate: true,
    disclaimer: 'All stops, energy, duration, and cost figures are estimates. Verify live availability and vehicle range on-site.',
  };
}

/**
 * Grounded AI helper interface (V1.5+, disabled by default until backend grounding & keys exist).
 * Non-negotiable rule (SPEC.md §10): NEVER invent availability, price, or compatibility.
 */
export interface GroundedAiAdapter {
  readonly providerKey: string;
  readonly enabled: boolean;
  classifyReport(input: { text: string; allowedCategories: string[] }): Promise<{ category: string; grounded: true }>;
}

export class DisabledAiAdapter implements GroundedAiAdapter {
  readonly providerKey = 'disabled';
  readonly enabled = false;
  async classifyReport(): Promise<{ category: string; grounded: true }> {
    throw new Error('AI adapter is disabled in V1.');
  }
}
