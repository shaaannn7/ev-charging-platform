import type {
  AccessType,
  ChargingMode,
  ChargingServiceType,
  CompatibilityStatus,
  ConnectorStandard,
  SpecVerificationStatus,
} from '@evplatform/shared-types';

export interface VehicleConnectorSpec {
  standard: ConnectorStandard;
  mode: ChargingMode;
  maxPowerKw: number;
  requiresAdapter: boolean;
  requiresPortableCharger: boolean;
}

export interface VehicleCompatibilityProfile {
  specStatus: SpecVerificationStatus;
  serviceType: ChargingServiceType;
  acSupported: boolean;
  dcSupported: boolean;
  maxAcKw: number | null;
  maxDcKw: number | null;
  voltageMinV: number | null;
  voltageMaxV: number | null;
  swapNetworkKey?: string | null;
  restrictions: string[];
  connectors: VehicleConnectorSpec[];
}

export interface ConnectorCompatibilityProfile {
  serviceType: ChargingServiceType;
  standard: ConnectorStandard | null;
  mode: ChargingMode | null;
  maxPowerKw: number | null;
  voltageMinV: number | null;
  voltageMaxV: number | null;
  requiresAdapter: boolean;
  requiresPortableCharger: boolean;
  swapNetworkKey?: string | null;
  accessType: AccessType;
  accessNote?: string | null;
}

export interface CompatibilityResult {
  status: CompatibilityStatus;
  mode: ChargingMode | null;
  maxPowerKw: number | null;
  limitations: string[];
  confidence: 'HIGH' | 'MEDIUM' | 'LOW';
  explanation: string;
}

function unknownResult(explanation: string, limitations: string[]): CompatibilityResult {
  return {
    status: 'UNKNOWN',
    mode: null,
    maxPowerKw: null,
    limitations,
    confidence: 'LOW',
    explanation,
  };
}

function accessLimitation(accessType: AccessType, accessNote?: string | null): string | null {
  switch (accessType) {
    case 'PUBLIC':
      return null;
    case 'SEMI_PUBLIC':
      return accessNote ?? 'Semi-public site; check opening hours or venue access rules.';
    case 'RESTRICTED_SOCIETY':
      return accessNote ?? 'Restricted residential society charger; resident/host permission required.';
    case 'FLEET_ONLY':
      return accessNote ?? 'Fleet-reserved charger; public access may be denied.';
    case 'CUSTOMER_ONLY':
      return accessNote ?? 'Customer-only venue charger; purchase or guest status may be required.';
    case 'UNKNOWN':
      return accessNote ?? 'Station access rules are unverified; plug fit does not guarantee entry.';
  }
}

/**
 * Pure EV charger compatibility engine (SPEC.md §6).
 * Rules:
 *  - Missing or UNVERIFIED/DEPRECATED vehicle specs yield UNKNOWN (never COMPATIBLE).
 *  - BATTERY_SWAP is matched as a service type (proprietary networks must match).
 *  - More powerful chargers are compatible; the vehicle caps charging speed.
 *  - Voltage ranges must overlap when both sides specify bounds.
 *  - Adapters, portable chargers, vehicle restrictions, and non-public access downgrade to CONDITIONAL.
 */
export function evaluateCompatibility(
  vehicle: VehicleCompatibilityProfile,
  connector: ConnectorCompatibilityProfile,
): CompatibilityResult {
  // 1. Spec confidence gate
  if (vehicle.specStatus === 'UNVERIFIED' || vehicle.specStatus === 'DEPRECATED') {
    return unknownResult(
      `Vehicle specification is ${vehicle.specStatus}; compatibility cannot be guaranteed.`,
      [`Vehicle spec status is ${vehicle.specStatus}.`],
    );
  }

  const baseConfidence: 'HIGH' | 'MEDIUM' = vehicle.specStatus === 'VERIFIED' ? 'HIGH' : 'MEDIUM';

  // 2. Service type check (BATTERY_SWAP vs PLUG_IN)
  if (vehicle.serviceType !== connector.serviceType) {
    return {
      status: 'INCOMPATIBLE',
      mode: null,
      maxPowerKw: null,
      limitations: ['Service type mismatch (plug-in vs battery swap).'],
      confidence: baseConfidence,
      explanation: `Vehicle uses ${vehicle.serviceType}, while this site provides ${connector.serviceType}.`,
    };
  }

  if (vehicle.serviceType === 'BATTERY_SWAP') {
    if (!vehicle.swapNetworkKey || !connector.swapNetworkKey) {
      return unknownResult('Battery swap network identity is missing for vehicle or station.', [
        'Missing swap network key.',
      ]);
    }
    if (vehicle.swapNetworkKey !== connector.swapNetworkKey) {
      return {
        status: 'INCOMPATIBLE',
        mode: null,
        maxPowerKw: null,
        limitations: ['Swap batteries are not interoperable across these networks.'],
        confidence: baseConfidence,
        explanation: `Vehicle uses swap network ${vehicle.swapNetworkKey}, but station belongs to ${connector.swapNetworkKey}.`,
      };
    }
    const limits: string[] = [];
    const accessMsg = accessLimitation(connector.accessType, connector.accessNote);
    if (accessMsg) limits.push(accessMsg);
    if (vehicle.restrictions.length > 0) limits.push(...vehicle.restrictions);
    return {
      status: limits.length > 0 ? 'CONDITIONAL' : 'COMPATIBLE',
      mode: null,
      maxPowerKw: null,
      limitations: limits,
      confidence: baseConfidence,
      explanation:
        limits.length > 0
          ? `Compatible swap network (${vehicle.swapNetworkKey}) with conditions.`
          : `Compatible battery swap network (${vehicle.swapNetworkKey}).`,
    };
  }

  // 3. Missing connector metadata gate for PLUG_IN
  if (!connector.standard || !connector.mode || connector.maxPowerKw === null || connector.maxPowerKw <= 0) {
    return unknownResult('Charger connector type, mode, or power rating is missing.', [
      'Incomplete station connector specification.',
    ]);
  }

  // 4. Charging mode capability check
  if (connector.mode === 'AC' && !vehicle.acSupported) {
    return {
      status: 'INCOMPATIBLE',
      mode: 'AC',
      maxPowerKw: null,
      limitations: ['Vehicle does not support AC charging.'],
      confidence: baseConfidence,
      explanation: 'Incompatible charging mode: this station is AC only.',
    };
  }
  if (connector.mode === 'DC' && !vehicle.dcSupported) {
    return {
      status: 'INCOMPATIBLE',
      mode: 'DC',
      maxPowerKw: null,
      limitations: ['Vehicle does not support DC fast charging.'],
      confidence: baseConfidence,
      explanation: 'Incompatible charging mode: this station is DC only.',
    };
  }

  // 5. Physical connector & mode match
  const matched = vehicle.connectors.find(
    (vc) => vc.standard === connector.standard && vc.mode === connector.mode,
  );
  if (!matched) {
    return {
      status: 'INCOMPATIBLE',
      mode: connector.mode,
      maxPowerKw: null,
      limitations: [`Vehicle does not support ${connector.standard} (${connector.mode}).`],
      confidence: baseConfidence,
      explanation: `Plug mismatch: vehicle lacks a compatible ${connector.standard} ${connector.mode} port.`,
    };
  }

  // 6. Voltage compatibility check (when both bounds provided)
  const vHasBounds = vehicle.voltageMinV !== null && vehicle.voltageMaxV !== null;
  const cHasBounds = connector.voltageMinV !== null && connector.voltageMaxV !== null;
  if (vHasBounds && cHasBounds) {
    const overlaps =
      vehicle.voltageMinV! <= connector.voltageMaxV! &&
      connector.voltageMinV! <= vehicle.voltageMaxV!;
    if (!overlaps) {
      return {
        status: 'INCOMPATIBLE',
        mode: connector.mode,
        maxPowerKw: null,
        limitations: ['Voltage window mismatch between vehicle and charger.'],
        confidence: baseConfidence,
        explanation: `Voltage mismatch: vehicle expects ${vehicle.voltageMinV}-${vehicle.voltageMaxV}V, charger outputs ${connector.voltageMinV}-${connector.voltageMaxV}V.`,
      };
    }
  }

  // 7. Compute capped charging speed: more powerful charger IS compatible; vehicle caps speed
  const modeCap = connector.mode === 'AC' ? vehicle.maxAcKw : vehicle.maxDcKw;
  const vehicleCap = modeCap !== null ? Math.min(matched.maxPowerKw, modeCap) : matched.maxPowerKw;
  const maxPowerKw = Math.min(vehicleCap, connector.maxPowerKw);

  const limitations: string[] = [];
  if (matched.requiresAdapter || connector.requiresAdapter) {
    limitations.push('Adapter required for physical/protocol connection.');
  }
  if (matched.requiresPortableCharger || connector.requiresPortableCharger) {
    limitations.push('Bring your vehicle portable charger.');
  }
  if (vehicle.restrictions.length > 0) {
    limitations.push(...vehicle.restrictions);
  }
  const accessMsg = accessLimitation(connector.accessType, connector.accessNote);
  if (accessMsg) {
    limitations.push(accessMsg);
  }
  if (vehicle.specStatus === 'PARTIAL') {
    limitations.push('Vehicle spec is PARTIAL; confirm connector/rate before detouring.');
  }

  const speedNote =
    connector.maxPowerKw > vehicleCap
      ? `Charger delivers ${connector.maxPowerKw} kW; your vehicle caps speed at ${maxPowerKw} kW.`
      : `Up to ${maxPowerKw} kW ${connector.mode}.`;

  const status: CompatibilityStatus = limitations.length > 0 ? 'CONDITIONAL' : 'COMPATIBLE';
  return {
    status,
    mode: connector.mode,
    maxPowerKw,
    limitations,
    confidence: baseConfidence,
    explanation: `${status === 'COMPATIBLE' ? 'Compatible' : 'Conditionally compatible'} (${connector.standard} ${connector.mode}). ${speedNote}`,
  };
}
