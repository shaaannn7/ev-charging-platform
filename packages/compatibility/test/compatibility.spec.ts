import { describe, expect, it } from 'vitest';
import {
  evaluateCompatibility,
  type ConnectorCompatibilityProfile,
  type VehicleCompatibilityProfile,
} from '../src/index.js';

const baseVehicle: VehicleCompatibilityProfile = {
  specStatus: 'VERIFIED',
  serviceType: 'PLUG_IN',
  acSupported: true,
  dcSupported: true,
  maxAcKw: 7.2,
  maxDcKw: 50,
  voltageMinV: 300,
  voltageMaxV: 420,
  restrictions: [],
  connectors: [
    { standard: 'CCS2', mode: 'DC', maxPowerKw: 50, requiresAdapter: false, requiresPortableCharger: false },
    { standard: 'TYPE_2_AC', mode: 'AC', maxPowerKw: 7.2, requiresAdapter: false, requiresPortableCharger: false },
  ],
};

const baseConnector: ConnectorCompatibilityProfile = {
  serviceType: 'PLUG_IN',
  standard: 'CCS2',
  mode: 'DC',
  maxPowerKw: 120,
  voltageMinV: 200,
  voltageMaxV: 500,
  requiresAdapter: false,
  requiresPortableCharger: false,
  accessType: 'PUBLIC',
};

describe('evaluateCompatibility — 100% branch coverage', () => {
  it('returns UNKNOWN for UNVERIFIED and DEPRECATED vehicle specs', () => {
    expect(evaluateCompatibility({ ...baseVehicle, specStatus: 'UNVERIFIED' }, baseConnector).status).toBe('UNKNOWN');
    expect(evaluateCompatibility({ ...baseVehicle, specStatus: 'DEPRECATED' }, baseConnector).status).toBe('UNKNOWN');
  });

  it('handles PARTIAL spec confidence as CONDITIONAL', () => {
    const res = evaluateCompatibility({ ...baseVehicle, specStatus: 'PARTIAL' }, baseConnector);
    expect(res.status).toBe('CONDITIONAL');
    expect(res.confidence).toBe('MEDIUM');
    expect(res.maxPowerKw).toBe(50);
  });

  it('handles service type mismatch and BATTERY_SWAP matching/mismatch/unknown', () => {
    const swapConn: ConnectorCompatibilityProfile = { ...baseConnector, serviceType: 'BATTERY_SWAP', swapNetworkKey: 'NET_A' };
    const swapVeh: VehicleCompatibilityProfile = { ...baseVehicle, serviceType: 'BATTERY_SWAP', swapNetworkKey: 'NET_A' };

    expect(evaluateCompatibility(baseVehicle, swapConn).status).toBe('INCOMPATIBLE');
    expect(evaluateCompatibility({ ...swapVeh, swapNetworkKey: null }, swapConn).status).toBe('UNKNOWN');
    expect(evaluateCompatibility(swapVeh, { ...swapConn, swapNetworkKey: null }).status).toBe('UNKNOWN');
    expect(evaluateCompatibility(swapVeh, { ...swapConn, swapNetworkKey: 'NET_B' }).status).toBe('INCOMPATIBLE');

    expect(evaluateCompatibility(swapVeh, swapConn).status).toBe('COMPATIBLE');
    expect(
      evaluateCompatibility(
        { ...swapVeh, restrictions: ['Commercial ID required'] },
        { ...swapConn, accessType: 'FLEET_ONLY' },
      ).status,
    ).toBe('CONDITIONAL');
  });

  it('returns UNKNOWN for incomplete plug-in connector metadata', () => {
    expect(evaluateCompatibility(baseVehicle, { ...baseConnector, standard: null }).status).toBe('UNKNOWN');
    expect(evaluateCompatibility(baseVehicle, { ...baseConnector, mode: null }).status).toBe('UNKNOWN');
    expect(evaluateCompatibility(baseVehicle, { ...baseConnector, maxPowerKw: null }).status).toBe('UNKNOWN');
    expect(evaluateCompatibility(baseVehicle, { ...baseConnector, maxPowerKw: 0 }).status).toBe('UNKNOWN');
  });

  it('returns INCOMPATIBLE for AC/DC mode mismatches and plug mismatch', () => {
    expect(
      evaluateCompatibility({ ...baseVehicle, acSupported: false }, { ...baseConnector, standard: 'TYPE_2_AC', mode: 'AC', maxPowerKw: 7.4 }).status,
    ).toBe('INCOMPATIBLE');
    expect(
      evaluateCompatibility({ ...baseVehicle, dcSupported: false }, baseConnector).status,
    ).toBe('INCOMPATIBLE');
    expect(
      evaluateCompatibility(baseVehicle, { ...baseConnector, standard: 'CHADEMO' }).status,
    ).toBe('INCOMPATIBLE');
  });

  it('checks voltage overlap and handles missing voltage bounds safely', () => {
    expect(
      evaluateCompatibility(baseVehicle, { ...baseConnector, voltageMinV: 600, voltageMaxV: 900 }).status,
    ).toBe('INCOMPATIBLE');
    expect(
      evaluateCompatibility(baseVehicle, { ...baseConnector, voltageMinV: null, voltageMaxV: null }).status,
    ).toBe('COMPATIBLE');
    expect(
      evaluateCompatibility({ ...baseVehicle, voltageMinV: null, voltageMaxV: null }, baseConnector).status,
    ).toBe('COMPATIBLE');
  });

  it('caps speed to min(vehicle, connector), handles null mode cap and slower charger', () => {
    const fastCharger = evaluateCompatibility(baseVehicle, { ...baseConnector, maxPowerKw: 120 });
    expect(fastCharger.status).toBe('COMPATIBLE');
    expect(fastCharger.maxPowerKw).toBe(50);
    expect(fastCharger.explanation).toContain('caps speed');

    const slowCharger = evaluateCompatibility(baseVehicle, { ...baseConnector, maxPowerKw: 30 });
    expect(slowCharger.maxPowerKw).toBe(30);
    expect(slowCharger.explanation).toContain('Up to 30 kW');

    const nullAcCap = evaluateCompatibility(
      { ...baseVehicle, maxAcKw: null },
      { ...baseConnector, standard: 'TYPE_2_AC', mode: 'AC', maxPowerKw: 22 },
    );
    expect(nullAcCap.maxPowerKw).toBe(7.2);

    const nullDcCap = evaluateCompatibility(
      { ...baseVehicle, maxDcKw: null },
      { ...baseConnector, maxPowerKw: 60 },
    );
    expect(nullDcCap.maxPowerKw).toBe(50);
  });

  it('flags adapter, portable charger, restrictions, and every non-public access type as CONDITIONAL', () => {
    expect(
      evaluateCompatibility(baseVehicle, { ...baseConnector, requiresAdapter: true }).status,
    ).toBe('CONDITIONAL');
    expect(
      evaluateCompatibility(
        {
          ...baseVehicle,
          connectors: [{ standard: 'CCS2', mode: 'DC', maxPowerKw: 50, requiresAdapter: true, requiresPortableCharger: true }],
        },
        baseConnector,
      ).status,
    ).toBe('CONDITIONAL');
    expect(
      evaluateCompatibility(baseVehicle, { ...baseConnector, requiresPortableCharger: true }).status,
    ).toBe('CONDITIONAL');
    expect(
      evaluateCompatibility({ ...baseVehicle, restrictions: ['Avoid above 45C'] }, baseConnector).status,
    ).toBe('CONDITIONAL');

    for (const accessType of ['SEMI_PUBLIC', 'RESTRICTED_SOCIETY', 'FLEET_ONLY', 'CUSTOMER_ONLY', 'UNKNOWN'] as const) {
      const r1 = evaluateCompatibility(baseVehicle, { ...baseConnector, accessType });
      expect(r1.status).toBe('CONDITIONAL');
      const r2 = evaluateCompatibility(baseVehicle, { ...baseConnector, accessType, accessNote: 'Custom gate note' });
      expect(r2.limitations).toContain('Custom gate note');
    }
  });
});
