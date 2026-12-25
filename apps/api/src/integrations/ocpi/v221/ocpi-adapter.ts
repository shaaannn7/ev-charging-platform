import type {
  AvailabilityStatus,
  ChargingProviderAdapter,
  ConnectorStandard,
  PaginatedProviderLocations,
  ProviderAvailability,
  ProviderCapabilities,
  ProviderLocation,
  ProviderTariff,
} from '@evplatform/shared-types';
import { computeFreshnessStatus } from '../../../community/freshness.js';
import { assertSafeOutboundUrl } from '../../ssrf-guard.js';

function mapOcpiStandard(std: string): ConnectorStandard {
  switch (std) {
    case 'IEC_62196_T2_COMBO':
      return 'CCS2';
    case 'IEC_62196_T2':
      return 'TYPE_2_AC';
    case 'CHADEMO':
      return 'CHADEMO';
    case 'GBT_DC':
      return 'GB_T_DC';
    case 'DOMESTIC_F':
      return 'IS_1293_16A_3PIN';
    default:
      return 'PROPRIETARY_OEM';
  }
}

function mapOcpiStatus(raw: string | undefined): AvailabilityStatus {
  switch (raw) {
    case 'AVAILABLE':
      return 'AVAILABLE';
    case 'CHARGING':
      return 'CHARGING';
    case 'RESERVED':
      return 'RESERVED';
    case 'INOPERATIVE':
      return 'OUT_OF_ORDER';
    case 'OUTOFORDER':
      return 'OUT_OF_ORDER';
    case 'BLOCKED':
      return 'OCCUPIED';
    default:
      // Never map unknown provider status to AVAILABLE (SPEC.md §0 rule 3)
      return 'UNKNOWN';
  }
}

export interface OcpiAdapterOptions {
  providerKey: string;
  baseUrl: string;
  token: string;
  isSandbox: boolean;
  allowlistHosts: string[];
  timeoutMs?: number;
  maxRetries?: number;
  minIntervalMs?: number;
  circuitFailureThreshold?: number;
}

export class OcpiV221ProviderAdapter implements ChargingProviderAdapter {
  readonly providerKey: string;
  readonly isSandbox: boolean;
  private readonly baseUrl: string;
  private readonly authHeader: string;
  private readonly allowlistHosts: string[];
  private readonly timeoutMs: number;
  private readonly maxRetries: number;
  private readonly minIntervalMs: number;
  private readonly failureThreshold: number;
  private lastCallAt = 0;
  private consecutiveFailures = 0;
  private circuitOpen = false;

  constructor(opts: OcpiAdapterOptions) {
    this.providerKey = opts.providerKey;
    this.isSandbox = opts.isSandbox;
    this.baseUrl = opts.baseUrl.replace(/\/+$/, '');
    this.authHeader = `Token ${Buffer.from(opts.token).toString('base64')}`;
    this.allowlistHosts = opts.allowlistHosts;
    this.timeoutMs = opts.timeoutMs ?? 5000;
    this.maxRetries = opts.maxRetries ?? 2;
    this.minIntervalMs = opts.minIntervalMs ?? 0;
    this.failureThreshold = opts.circuitFailureThreshold ?? 3;
  }

  getCircuitState(): 'CLOSED' | 'OPEN' {
    return this.circuitOpen ? 'OPEN' : 'CLOSED';
  }

  private async requestJson<T>(path: string): Promise<T> {
    if (this.circuitOpen) {
      throw new Error(`CIRCUIT_OPEN for provider ${this.providerKey}`);
    }
    const target = assertSafeOutboundUrl(`${this.baseUrl}${path}`, this.allowlistHosts);

    // Simple spacing rate limiter
    if (this.minIntervalMs > 0) {
      const wait = this.minIntervalMs - (Date.now() - this.lastCallAt);
      if (wait > 0) await new Promise((r) => setTimeout(r, wait));
    }
    this.lastCallAt = Date.now();

    let lastErr: unknown;
    for (let attempt = 0; attempt <= this.maxRetries; attempt++) {
      const controller = new AbortController();
      const timer = setTimeout(() => controller.abort(), this.timeoutMs);
      try {
        // redirect: 'error' prevents SSRF redirect-chain bypasses
        const res = await fetch(target.toString(), {
          method: 'GET',
          headers: { Authorization: this.authHeader, Accept: 'application/json' },
          redirect: 'error',
          signal: controller.signal,
        });
        clearTimeout(timer);
        if (!res.ok) throw new Error(`HTTP_${res.status}`);
        const json = (await res.json()) as { data: T };
        this.consecutiveFailures = 0;
        return json.data;
      } catch (err) {
        clearTimeout(timer);
        lastErr = err;
        if (attempt < this.maxRetries) {
          await new Promise((r) => setTimeout(r, 25 * 2 ** attempt));
        }
      }
    }

    this.consecutiveFailures++;
    if (this.consecutiveFailures >= this.failureThreshold) {
      this.circuitOpen = true;
    }
    throw lastErr instanceof Error ? lastErr : new Error('OCPI_REQUEST_FAILED');
  }

  async getCapabilities(): Promise<ProviderCapabilities> {
    return { locations: true, tariffs: true, availability: true, sessionsV2: false, remoteStartStopV2: false };
  }

  async getLocations(cursor?: string): Promise<PaginatedProviderLocations> {
    const raw = await this.requestJson<Array<Record<string, unknown>>>(
      cursor ? `/ocpi/2.2.1/locations?offset=${encodeURIComponent(cursor)}` : '/ocpi/2.2.1/locations',
    );
    const items: ProviderLocation[] = raw.map((loc) => {
      const coords = loc.coordinates as { latitude: string; longitude: string };
      const evses = ((loc.evses as Array<Record<string, unknown>>) ?? []).map((e) => ({
        externalId: String(e.uid),
        evseUid: String(e.uid),
        status: mapOcpiStatus(typeof e.status === 'string' ? e.status : undefined),
        originalStatus: typeof e.status === 'string' ? e.status : null,
        lastUpdatedAt: typeof e.last_updated === 'string' ? e.last_updated : null,
        connectors: ((e.connectors as Array<Record<string, unknown>>) ?? []).map((c) => ({
          externalId: String(c.id),
          standard: mapOcpiStandard(String(c.standard)),
          mode: c.power_type === 'DC' ? ('DC' as const) : ('AC' as const),
          maxPowerKw: Number(c.max_electric_power ?? 0) / 1000,
          voltageMaxV: typeof c.max_voltage === 'number' ? c.max_voltage : null,
          tariffIds: Array.isArray(c.tariff_ids) ? c.tariff_ids.map(String) : [],
        })),
      }));
      return {
        externalId: String(loc.id),
        name: String(loc.name),
        operatorName: this.isSandbox ? 'SANDBOX Demo CPO' : this.providerKey,
        address: String(loc.address ?? ''),
        city: String(loc.city ?? ''),
        state: typeof loc.state === 'string' ? loc.state : null,
        latitude: Number(coords.latitude),
        longitude: Number(coords.longitude),
        serviceType: 'PLUG_IN',
        accessType: 'PUBLIC',
        sourceType: this.isSandbox ? 'OCPI_SANDBOX' : 'DIRECT_CPO',
        sourceName: this.providerKey,
        lastUpdatedAt: typeof loc.last_updated === 'string' ? loc.last_updated : null,
        evses,
      };
    });
    return { items, nextCursor: null };
  }

  async getLocation(externalId: string): Promise<ProviderLocation | null> {
    const all = await this.getLocations();
    return all.items.find((i) => i.externalId === externalId) ?? null;
  }

  async getTariffs(_externalId: string): Promise<ProviderTariff[]> {
    const raw = await this.requestJson<Array<Record<string, unknown>>>('/ocpi/2.2.1/tariffs');
    return raw.map((t) => ({
      externalId: String(t.id),
      currency: String(t.currency ?? 'INR'),
      components: ((t.elements as Array<{ price_components?: Array<Record<string, unknown>> }>) ?? [])
        .flatMap((el) => el.price_components ?? [])
        .map((pc) => ({
          type: (String(pc.type) as 'ENERGY' | 'TIME' | 'FLAT' | 'PARKING'),
          price: Number(pc.price),
          stepSize: Number(pc.step_size ?? 1),
        })),
      validFrom: null,
      validUntil: null,
      lastUpdatedAt: typeof t.last_updated === 'string' ? t.last_updated : null,
    }));
  }

  async getAvailability(externalId: string): Promise<ProviderAvailability> {
    const loc = await this.getLocation(externalId);
    const now = new Date();
    return {
      externalLocationId: externalId,
      receivedAt: now.toISOString(),
      evses: (loc?.evses ?? []).map((e) => ({
        externalEvseId: e.externalId,
        status: e.status,
        originalStatus: e.originalStatus,
        providerUpdatedAt: e.lastUpdatedAt,
        freshnessStatus: computeFreshnessStatus({
          sourceTimestamp: e.lastUpdatedAt ? new Date(e.lastUpdatedAt) : null,
          now,
        }),
      })),
    };
  }
}
