import type {
  AvailabilityStatus,
  ChargingMode,
  ChargingServiceType,
  ConnectorStandard,
  DataSourceType,
  FreshnessStatus,
} from './domain.js';

export interface ProviderCapabilities {
  locations: boolean;
  tariffs: boolean;
  availability: boolean;
  sessionsV2: boolean;
  remoteStartStopV2: boolean;
}

export interface ProviderConnectorInput {
  externalId: string;
  standard: ConnectorStandard;
  mode: ChargingMode;
  maxPowerKw: number;
  voltageMinV?: number | null;
  voltageMaxV?: number | null;
  requiresAdapter?: boolean;
  requiresPortableCharger?: boolean;
  tariffIds?: string[];
}

export interface ProviderEvseInput {
  externalId: string;
  evseUid?: string;
  status: AvailabilityStatus;
  originalStatus: string | null;
  lastUpdatedAt: string | null;
  connectors: ProviderConnectorInput[];
}

export interface ProviderLocation {
  externalId: string;
  name: string;
  operatorName: string;
  address: string;
  city: string;
  state?: string | null;
  pincode?: string | null;
  latitude: number;
  longitude: number;
  serviceType: ChargingServiceType;
  accessType: string;
  sourceType: DataSourceType;
  sourceName: string;
  lastUpdatedAt: string | null;
  evses: ProviderEvseInput[];
}

export interface PaginatedProviderLocations {
  items: ProviderLocation[];
  nextCursor: string | null;
}

export interface ProviderTariff {
  externalId: string;
  currency: string;
  components: Array<{
    type: 'ENERGY' | 'TIME' | 'FLAT' | 'PARKING';
    price: number;
    stepSize: number;
  }>;
  validFrom: string | null;
  validUntil: string | null;
  lastUpdatedAt: string | null;
}

export interface ProviderAvailability {
  externalLocationId: string;
  evses: Array<{
    externalEvseId: string;
    status: AvailabilityStatus;
    originalStatus: string | null;
    providerUpdatedAt: string | null;
    freshnessStatus: FreshnessStatus;
  }>;
  receivedAt: string;
}

export interface StartSessionRequest {
  externalLocationId: string;
  externalEvseId: string;
  connectorId: string;
  idempotencyKey: string;
}

export interface ProviderSession {
  externalSessionId: string;
  status: string;
  startedAt: string;
  energyKwh: number;
}

/**
 * Provider adapter contract from SPEC.md §6.
 * Optional V2 methods must only be called if getCapabilities() allows.
 */
export interface ChargingProviderAdapter {
  readonly providerKey: string;
  readonly isSandbox: boolean;
  getCapabilities(): Promise<ProviderCapabilities>;
  getLocations(cursor?: string): Promise<PaginatedProviderLocations>;
  getLocation(externalId: string): Promise<ProviderLocation | null>;
  getTariffs(externalId: string): Promise<ProviderTariff[]>;
  getAvailability(externalId: string): Promise<ProviderAvailability>;
  startSession?(request: StartSessionRequest): Promise<ProviderSession>;
  stopSession?(sessionId: string): Promise<ProviderSession>;
}

export interface OtpDeliveryResult {
  provider: string;
  accepted: boolean;
  isSandbox: boolean;
  messageId?: string;
}

export interface OtpDeliveryAdapter {
  readonly providerName: string;
  readonly isSandbox: boolean;
  sendOtp(phoneE164: string, code: string, ttlSeconds: number): Promise<OtpDeliveryResult>;
}
