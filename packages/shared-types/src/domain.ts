export interface ApiMeta {
  page?: number;
  limit?: number;
  total?: number;
  cursor?: string | null;
  hasMore?: boolean;
  isSandboxData?: boolean;
  [key: string]: unknown;
}

export interface ApiSuccess<T> {
  data: T;
  meta: ApiMeta;
  requestId: string;
}

export interface ApiErrorBody {
  code: string;
  message: string;
  details?: unknown;
}

export interface ApiError {
  error: ApiErrorBody;
  requestId: string;
}

export type VehicleCategory =
  | 'TWO_WHEELER'
  | 'THREE_WHEELER'
  | 'FOUR_WHEELER'
  | 'COMMERCIAL';

/**
 * Plug connector standards per SPEC.md §6.
 * IMPORTANT: BATTERY_SWAP is a ServiceType, NEVER a ConnectorStandard.
 */
export type ConnectorStandard =
  | 'CCS2'
  | 'TYPE_2_AC'
  | 'CHADEMO'
  | 'GB_T_DC'
  | 'BHARAT_AC_001'
  | 'BHARAT_DC_001'
  | 'LECCS'
  | 'IS_1293_16A_3PIN'
  | 'PROPRIETARY_OEM';

export type ChargingServiceType = 'PLUG_IN' | 'BATTERY_SWAP';
export type ChargingMode = 'AC' | 'DC';

export type SpecVerificationStatus =
  | 'VERIFIED'
  | 'PARTIAL'
  | 'UNVERIFIED'
  | 'DEPRECATED';

export type AvailabilityStatus =
  | 'AVAILABLE'
  | 'OCCUPIED'
  | 'CHARGING'
  | 'RESERVED'
  | 'OUT_OF_ORDER'
  | 'OFFLINE'
  | 'UNKNOWN';

export type FreshnessStatus =
  | 'LIVE'
  | 'RECENTLY_UPDATED'
  | 'OUTDATED'
  | 'USER_REPORTED'
  | 'UNVERIFIED';

export type CompatibilityStatus =
  | 'COMPATIBLE'
  | 'CONDITIONAL'
  | 'INCOMPATIBLE'
  | 'UNKNOWN';

export type DataSourceType =
  | 'AGGREGATOR'
  | 'DIRECT_CPO'
  | 'OCPI_SANDBOX'
  | 'COMMUNITY'
  | 'ADMIN'
  | 'DEV_SEED_UNVERIFIED';

export type AccessType =
  | 'PUBLIC'
  | 'SEMI_PUBLIC'
  | 'RESTRICTED_SOCIETY'
  | 'FLEET_ONLY'
  | 'CUSTOMER_ONLY'
  | 'UNKNOWN';

export interface ProvenanceFields {
  sourceType: DataSourceType;
  sourceName: string;
  verifiedAt: string | null;
  freshnessStatus: FreshnessStatus;
}

export type RoleName = 'USER' | 'MODERATOR' | 'ADMIN' | 'SUPER_ADMIN';

export type ReportCategory =
  | 'NOT_WORKING'
  | 'OCCUPIED_ICED'
  | 'WRONG_CONNECTOR'
  | 'WRONG_TARIFF'
  | 'WRONG_LOCATION'
  | 'ACCESS_RESTRICTED'
  | 'DUPLICATE_STATION'
  | 'OTHER';

export type ReportStatus = 'PENDING' | 'APPROVED' | 'REJECTED' | 'DUPLICATE_FLAGGED';

export type PaymentSessionState =
  | 'PENDING'
  | 'AUTHORIZED'
  | 'ACTIVE'
  | 'COMPLETED'
  | 'FAILED'
  | 'CANCELLED'
  | 'REFUND_PENDING';
