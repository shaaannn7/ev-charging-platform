-- 0001_v1_schema.up.sql
-- V1 canonical schema for [BRAND_NAME] (PostgreSQL 16 + PostGIS 3.4)
-- Non-negotiable invariants (SPEC.md §5, §6, §9):
--   - UUID PKs, timestamptz UTC, explicit FKs and CHECKs
--   - GEOGRAPHY(Point, 4326) + GiST index
--   - Reject (0,0) and enforce India sanity bounds (6.0..38.0 lat, 67.5..98.0 lng)
--   - Provenance on external/station/spec/tariff records
--   - BATTERY_SWAP is a service_type, NEVER a connector_standard
--   - Unique (provider_id, external_id) on provider_locations

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- =====================
-- 1. ENUMS
-- =====================
CREATE TYPE vehicle_category AS ENUM ('TWO_WHEELER', 'THREE_WHEELER', 'FOUR_WHEELER', 'COMMERCIAL');
CREATE TYPE charging_service_type AS ENUM ('PLUG_IN', 'BATTERY_SWAP');
CREATE TYPE charging_mode AS ENUM ('AC', 'DC');
CREATE TYPE connector_standard_code AS ENUM (
  'CCS2', 'TYPE_2_AC', 'CHADEMO', 'GB_T_DC',
  'BHARAT_AC_001', 'BHARAT_DC_001', 'LECCS', 'IS_1293_16A_3PIN', 'PROPRIETARY_OEM'
);
CREATE TYPE spec_verification_status AS ENUM ('VERIFIED', 'PARTIAL', 'UNVERIFIED', 'DEPRECATED');
CREATE TYPE availability_status AS ENUM (
  'AVAILABLE', 'OCCUPIED', 'CHARGING', 'RESERVED', 'OUT_OF_ORDER', 'OFFLINE', 'UNKNOWN'
);
CREATE TYPE freshness_status AS ENUM ('LIVE', 'RECENTLY_UPDATED', 'OUTDATED', 'USER_REPORTED', 'UNVERIFIED');
CREATE TYPE data_source_type AS ENUM (
  'AGGREGATOR', 'DIRECT_CPO', 'OCPI_SANDBOX', 'COMMUNITY', 'ADMIN', 'DEV_SEED_UNVERIFIED'
);
CREATE TYPE access_type AS ENUM (
  'PUBLIC', 'SEMI_PUBLIC', 'RESTRICTED_SOCIETY', 'FLEET_ONLY', 'CUSTOMER_ONLY', 'UNKNOWN'
);
CREATE TYPE report_category AS ENUM (
  'NOT_WORKING', 'OCCUPIED_ICED', 'WRONG_CONNECTOR', 'WRONG_TARIFF',
  'WRONG_LOCATION', 'ACCESS_RESTRICTED', 'DUPLICATE_STATION', 'OTHER'
);
CREATE TYPE report_status AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'DUPLICATE_FLAGGED');
CREATE TYPE role_name AS ENUM ('USER', 'MODERATOR', 'ADMIN', 'SUPER_ADMIN');
CREATE TYPE tariff_component_type AS ENUM ('ENERGY', 'TIME', 'FLAT', 'PARKING');
CREATE TYPE merge_candidate_status AS ENUM ('PENDING', 'MERGED', 'REJECTED_SEPARATE', 'DEFERRED');

-- =====================
-- 2. IDENTITY & RBAC
-- =====================
CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  phone_e164 text NOT NULL UNIQUE CHECK (phone_e164 ~ '^\+[1-9][0-9]{7,14}$'),
  full_name text,
  email text,
  language_code text NOT NULL DEFAULT 'en',
  is_active boolean NOT NULL DEFAULT true,
  is_suspended boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

CREATE TABLE user_devices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  device_label text,
  platform text NOT NULL DEFAULT 'android',
  app_version text,
  last_seen_at timestamptz NOT NULL DEFAULT now(),
  revoked_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_user_devices_user ON user_devices(user_id);

CREATE TABLE user_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  device_id uuid REFERENCES user_devices(id) ON DELETE SET NULL,
  refresh_token_hash text NOT NULL UNIQUE,
  token_family_id uuid NOT NULL,
  replaced_by_session_id uuid REFERENCES user_sessions(id) ON DELETE SET NULL,
  ip_address text,
  user_agent text,
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz,
  reuse_detected_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_user_sessions_user ON user_sessions(user_id);
CREATE INDEX idx_user_sessions_family ON user_sessions(token_family_id);

CREATE TABLE otp_verification_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  phone_e164 text NOT NULL CHECK (phone_e164 ~ '^\+[1-9][0-9]{7,14}$'),
  otp_hmac text NOT NULL,
  salt text NOT NULL,
  provider text NOT NULL,
  attempts_used integer NOT NULL DEFAULT 0 CHECK (attempts_used >= 0),
  max_attempts integer NOT NULL DEFAULT 5 CHECK (max_attempts > 0),
  request_ip text,
  expires_at timestamptz NOT NULL,
  consumed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_otp_phone_created ON otp_verification_attempts(phone_e164, created_at DESC);

CREATE TABLE user_preferences (
  user_id uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  preferred_language text NOT NULL DEFAULT 'en',
  distance_unit text NOT NULL DEFAULT 'km' CHECK (distance_unit IN ('km')),
  notify_report_updates boolean NOT NULL DEFAULT true,
  notify_station_alerts boolean NOT NULL DEFAULT false,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name role_name NOT NULL UNIQUE,
  description text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE permissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  description text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE role_permissions (
  role_id uuid NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
  permission_id uuid NOT NULL REFERENCES permissions(id) ON DELETE CASCADE,
  PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE user_roles (
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role_id uuid NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
  granted_by uuid REFERENCES users(id) ON DELETE SET NULL,
  granted_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, role_id)
);

-- =====================
-- 3. VEHICLES & CONNECTORS
-- =====================
CREATE TABLE manufacturers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text NOT NULL UNIQUE,
  name text NOT NULL UNIQUE,
  country_code text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE vehicle_models (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  manufacturer_id uuid NOT NULL REFERENCES manufacturers(id) ON DELETE RESTRICT,
  slug text NOT NULL,
  name text NOT NULL,
  category vehicle_category NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (manufacturer_id, slug)
);

CREATE TABLE vehicle_variants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  model_id uuid NOT NULL REFERENCES vehicle_models(id) ON DELETE RESTRICT,
  slug text NOT NULL,
  name text NOT NULL,
  model_year integer CHECK (model_year IS NULL OR (model_year BETWEEN 2010 AND 2035)),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (model_id, slug, model_year)
);

CREATE TABLE vehicles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id uuid NOT NULL UNIQUE REFERENCES vehicle_variants(id) ON DELETE RESTRICT,
  category vehicle_category NOT NULL,
  service_type charging_service_type NOT NULL DEFAULT 'PLUG_IN',
  swap_network_key text,
  battery_gross_kwh numeric(6,2) CHECK (battery_gross_kwh IS NULL OR battery_gross_kwh > 0),
  battery_usable_kwh numeric(6,2) CHECK (battery_usable_kwh IS NULL OR battery_usable_kwh > 0),
  ac_supported boolean NOT NULL DEFAULT false,
  dc_supported boolean NOT NULL DEFAULT false,
  max_ac_kw numeric(6,2) CHECK (max_ac_kw IS NULL OR max_ac_kw >= 0),
  max_dc_kw numeric(6,2) CHECK (max_dc_kw IS NULL OR max_dc_kw >= 0),
  voltage_min_v numeric(6,1) CHECK (voltage_min_v IS NULL OR voltage_min_v > 0),
  voltage_max_v numeric(6,1) CHECK (voltage_max_v IS NULL OR voltage_max_v > 0),
  restrictions text[] NOT NULL DEFAULT '{}',
  source_type data_source_type NOT NULL,
  source_name text NOT NULL,
  source_url text,
  spec_status spec_verification_status NOT NULL DEFAULT 'UNVERIFIED',
  verified_at timestamptz,
  freshness_status freshness_status NOT NULL DEFAULT 'UNVERIFIED',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CHECK (voltage_min_v IS NULL OR voltage_max_v IS NULL OR voltage_max_v >= voltage_min_v),
  CHECK (battery_gross_kwh IS NULL OR battery_usable_kwh IS NULL OR battery_usable_kwh <= battery_gross_kwh)
);

CREATE TABLE connector_standards (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code connector_standard_code NOT NULL UNIQUE,
  display_name text NOT NULL,
  standard_ref text,
  supported_modes charging_mode[] NOT NULL,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE vehicle_connectors (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vehicle_id uuid NOT NULL REFERENCES vehicles(id) ON DELETE CASCADE,
  connector_standard_id uuid NOT NULL REFERENCES connector_standards(id) ON DELETE RESTRICT,
  mode charging_mode NOT NULL,
  max_power_kw numeric(6,2) NOT NULL CHECK (max_power_kw > 0),
  requires_adapter boolean NOT NULL DEFAULT false,
  requires_portable_charger boolean NOT NULL DEFAULT false,
  protocol text,
  notes text,
  UNIQUE (vehicle_id, connector_standard_id, mode)
);

CREATE TABLE vehicle_specification_sources (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  vehicle_id uuid NOT NULL REFERENCES vehicles(id) ON DELETE CASCADE,
  source_type data_source_type NOT NULL,
  source_name text NOT NULL,
  source_url text,
  notes text,
  verified_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE user_vehicles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  vehicle_id uuid NOT NULL REFERENCES vehicles(id) ON DELETE RESTRICT,
  nickname text,
  is_primary boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);
CREATE UNIQUE INDEX idx_user_vehicles_one_primary
  ON user_vehicles(user_id)
  WHERE is_primary = true AND deleted_at IS NULL;
CREATE INDEX idx_user_vehicles_user ON user_vehicles(user_id) WHERE deleted_at IS NULL;

-- =====================
-- 4. CHARGING, OPERATORS & CANONICAL STATIONS
-- =====================
CREATE TABLE pilot_regions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text NOT NULL UNIQUE,
  name text NOT NULL,
  region_type text NOT NULL CHECK (region_type IN ('CITY', 'CORRIDOR', 'METRO', 'STATE')),
  is_active boolean NOT NULL DEFAULT true,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE operators (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_key text NOT NULL UNIQUE,
  name text NOT NULL,
  is_sandbox boolean NOT NULL DEFAULT false,
  protocol text NOT NULL DEFAULT 'MANUAL',
  website_url text,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Encrypted secrets only; NEVER returned in API responses or logs
CREATE TABLE provider_credentials (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  operator_id uuid NOT NULL UNIQUE REFERENCES operators(id) ON DELETE CASCADE,
  encrypted_payload text NOT NULL,
  encryption_key_version text NOT NULL DEFAULT 'v1',
  rotated_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE charging_stations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  operator_id uuid REFERENCES operators(id) ON DELETE SET NULL,
  pilot_region_id uuid REFERENCES pilot_regions(id) ON DELETE SET NULL,
  name text NOT NULL,
  address text NOT NULL,
  city text NOT NULL,
  state text,
  pincode text,
  latitude double precision NOT NULL,
  longitude double precision NOT NULL,
  location geography(Point, 4326) NOT NULL,
  service_type charging_service_type NOT NULL DEFAULT 'PLUG_IN',
  swap_network_key text,
  access_type access_type NOT NULL DEFAULT 'UNKNOWN',
  access_notes text,
  source_type data_source_type NOT NULL,
  source_name text NOT NULL,
  verified_at timestamptz,
  freshness_status freshness_status NOT NULL DEFAULT 'UNVERIFIED',
  qualitative_reliability text NOT NULL DEFAULT 'UNVERIFIED_NEW',
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  -- Reject (0,0) and enforce India sanity bounding box
  CHECK (NOT (latitude = 0 AND longitude = 0)),
  CHECK (latitude BETWEEN 6.0 AND 38.0),
  CHECK (longitude BETWEEN 67.5 AND 98.0)
);
CREATE INDEX idx_charging_stations_geo ON charging_stations USING gist(location) WHERE deleted_at IS NULL;
CREATE INDEX idx_charging_stations_name_trgm ON charging_stations USING gin(name gin_trgm_ops);
CREATE INDEX idx_charging_stations_city ON charging_stations(lower(city)) WHERE deleted_at IS NULL;
CREATE INDEX idx_charging_stations_operator ON charging_stations(operator_id) WHERE deleted_at IS NULL;

CREATE TABLE provider_locations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_id uuid NOT NULL REFERENCES operators(id) ON DELETE CASCADE,
  external_id text NOT NULL,
  name text NOT NULL,
  address text,
  city text,
  latitude double precision NOT NULL,
  longitude double precision NOT NULL,
  location geography(Point, 4326) NOT NULL,
  source_type data_source_type NOT NULL,
  source_name text NOT NULL,
  last_synced_at timestamptz,
  verified_at timestamptz,
  freshness_status freshness_status NOT NULL DEFAULT 'UNVERIFIED',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (provider_id, external_id),
  CHECK (NOT (latitude = 0 AND longitude = 0)),
  CHECK (latitude BETWEEN 6.0 AND 38.0),
  CHECK (longitude BETWEEN 67.5 AND 98.0)
);
CREATE INDEX idx_provider_locations_geo ON provider_locations USING gist(location);

-- Separate raw payload table; store only when contract & privacy allow
CREATE TABLE provider_raw_payloads (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_id uuid NOT NULL REFERENCES operators(id) ON DELETE CASCADE,
  external_id text NOT NULL,
  payload_type text NOT NULL,
  storage_allowed boolean NOT NULL DEFAULT false,
  payload_json jsonb,
  received_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_provider_raw_received ON provider_raw_payloads(provider_id, received_at DESC);

CREATE TABLE station_provider_mappings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  station_id uuid NOT NULL REFERENCES charging_stations(id) ON DELETE CASCADE,
  provider_location_id uuid NOT NULL UNIQUE REFERENCES provider_locations(id) ON DELETE CASCADE,
  confidence text NOT NULL CHECK (confidence IN ('EXACT', 'HIGH', 'ADMIN_APPROVED')),
  mapped_by uuid REFERENCES users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE station_merge_candidates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  station_a_id uuid NOT NULL REFERENCES charging_stations(id) ON DELETE CASCADE,
  station_b_id uuid NOT NULL REFERENCES charging_stations(id) ON DELETE CASCADE,
  distance_meters double precision NOT NULL CHECK (distance_meters >= 0),
  signals_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  status merge_candidate_status NOT NULL DEFAULT 'PENDING',
  reviewed_by uuid REFERENCES users(id) ON DELETE SET NULL,
  reviewed_at timestamptz,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (station_a_id <> station_b_id)
);
CREATE INDEX idx_merge_candidates_status ON station_merge_candidates(status);

CREATE TABLE evses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  station_id uuid NOT NULL REFERENCES charging_stations(id) ON DELETE CASCADE,
  evse_uid text,
  external_id text,
  physical_reference text,
  service_type charging_service_type NOT NULL DEFAULT 'PLUG_IN',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);
CREATE INDEX idx_evses_station ON evses(station_id) WHERE deleted_at IS NULL;

CREATE TABLE connectors (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  evse_id uuid NOT NULL REFERENCES evses(id) ON DELETE CASCADE,
  connector_standard_id uuid REFERENCES connector_standards(id) ON DELETE RESTRICT,
  external_id text,
  mode charging_mode,
  max_power_kw numeric(6,2) CHECK (max_power_kw IS NULL OR max_power_kw > 0),
  voltage_min_v numeric(6,1),
  voltage_max_v numeric(6,1),
  amperage_max_a numeric(6,1),
  protocol text,
  requires_adapter boolean NOT NULL DEFAULT false,
  requires_portable_charger boolean NOT NULL DEFAULT false,
  source_type data_source_type NOT NULL,
  source_name text NOT NULL,
  verified_at timestamptz,
  freshness_status freshness_status NOT NULL DEFAULT 'UNVERIFIED',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);
CREATE INDEX idx_connectors_evse ON connectors(evse_id) WHERE deleted_at IS NULL;

CREATE TABLE tariffs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  operator_id uuid REFERENCES operators(id) ON DELETE SET NULL,
  external_id text,
  station_id uuid REFERENCES charging_stations(id) ON DELETE CASCADE,
  connector_id uuid REFERENCES connectors(id) ON DELETE CASCADE,
  currency char(3) NOT NULL DEFAULT 'INR',
  tax_included boolean,
  valid_from timestamptz,
  valid_until timestamptz,
  source_type data_source_type NOT NULL,
  source_name text NOT NULL,
  verified_at timestamptz,
  freshness_status freshness_status NOT NULL DEFAULT 'UNVERIFIED',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (valid_from IS NULL OR valid_until IS NULL OR valid_until >= valid_from)
);
CREATE UNIQUE INDEX idx_tariffs_provider_ext ON tariffs(operator_id, external_id)
  WHERE operator_id IS NOT NULL AND external_id IS NOT NULL;
CREATE INDEX idx_tariffs_station ON tariffs(station_id);

CREATE TABLE tariff_components (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tariff_id uuid NOT NULL REFERENCES tariffs(id) ON DELETE CASCADE,
  component_type tariff_component_type NOT NULL,
  price numeric(10,4) NOT NULL CHECK (price >= 0),
  step_size numeric(10,4) NOT NULL DEFAULT 1 CHECK (step_size > 0),
  gst_rate_pct numeric(5,2) CHECK (gst_rate_pct IS NULL OR (gst_rate_pct >= 0 AND gst_rate_pct <= 100)),
  restrictions_json jsonb
);

CREATE TABLE station_operating_hours (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  station_id uuid NOT NULL REFERENCES charging_stations(id) ON DELETE CASCADE,
  day_of_week smallint NOT NULL CHECK (day_of_week BETWEEN 0 AND 6),
  is_24x7 boolean NOT NULL DEFAULT false,
  is_closed boolean NOT NULL DEFAULT false,
  open_time time,
  close_time time,
  UNIQUE (station_id, day_of_week)
);

CREATE TABLE charging_access_restrictions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  station_id uuid NOT NULL REFERENCES charging_stations(id) ON DELETE CASCADE,
  restriction_type text NOT NULL,
  description text NOT NULL,
  requires_rfid boolean NOT NULL DEFAULT false,
  requires_membership boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- =====================
-- 5. QUALITY, AVAILABILITY & SYNC
-- =====================
CREATE TABLE availability_current (
  evse_id uuid PRIMARY KEY REFERENCES evses(id) ON DELETE CASCADE,
  status availability_status NOT NULL DEFAULT 'UNKNOWN',
  original_status text,
  source_type data_source_type NOT NULL,
  source_name text NOT NULL,
  provider_updated_at timestamptz,
  received_at timestamptz NOT NULL DEFAULT now(),
  synced_at timestamptz NOT NULL DEFAULT now(),
  freshness_status freshness_status NOT NULL DEFAULT 'UNVERIFIED'
);

CREATE TABLE availability_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  evse_id uuid NOT NULL REFERENCES evses(id) ON DELETE CASCADE,
  status availability_status NOT NULL,
  original_status text,
  source_type data_source_type NOT NULL,
  provider_updated_at timestamptz,
  received_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_availability_history_evse_time ON availability_history(evse_id, received_at DESC);

CREATE TABLE provider_sync_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  operator_id uuid NOT NULL REFERENCES operators(id) ON DELETE CASCADE,
  job_type text NOT NULL,
  started_at timestamptz NOT NULL DEFAULT now(),
  finished_at timestamptz,
  records_received integer NOT NULL DEFAULT 0,
  records_processed integer NOT NULL DEFAULT 0,
  records_rejected integer NOT NULL DEFAULT 0,
  error_summary text,
  status text NOT NULL CHECK (status IN ('RUNNING', 'SUCCEEDED', 'PARTIAL', 'FAILED'))
);
CREATE INDEX idx_sync_logs_operator_time ON provider_sync_logs(operator_id, started_at DESC);

CREATE TABLE provider_health (
  operator_id uuid PRIMARY KEY REFERENCES operators(id) ON DELETE CASCADE,
  circuit_state text NOT NULL DEFAULT 'CLOSED' CHECK (circuit_state IN ('CLOSED', 'OPEN', 'HALF_OPEN')),
  consecutive_failures integer NOT NULL DEFAULT 0,
  last_success_at timestamptz,
  last_failure_at timestamptz,
  last_error_summary text,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE data_quality_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  operator_id uuid REFERENCES operators(id) ON DELETE SET NULL,
  station_id uuid REFERENCES charging_stations(id) ON DELETE SET NULL,
  event_type text NOT NULL,
  severity text NOT NULL CHECK (severity IN ('INFO', 'WARN', 'ERROR')),
  details_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  resolved_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- =====================
-- 6. COMMUNITY & SUPPORT
-- =====================
CREATE TABLE saved_stations (
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  station_id uuid NOT NULL REFERENCES charging_stations(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, station_id)
);

CREATE TABLE user_reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  station_id uuid NOT NULL REFERENCES charging_stations(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  category report_category NOT NULL,
  description text,
  status report_status NOT NULL DEFAULT 'PENDING',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_user_reports_station ON user_reports(station_id, created_at DESC);
CREATE INDEX idx_user_reports_user ON user_reports(user_id, created_at DESC);
CREATE INDEX idx_user_reports_status ON user_reports(status);

CREATE TABLE report_evidence (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id uuid NOT NULL REFERENCES user_reports(id) ON DELETE CASCADE,
  object_key text NOT NULL UNIQUE,
  mime_type text NOT NULL CHECK (mime_type IN ('image/jpeg', 'image/png', 'image/webp')),
  size_bytes integer NOT NULL CHECK (size_bytes > 0 AND size_bytes <= 5242880),
  exif_stripped boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE report_moderation (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id uuid NOT NULL REFERENCES user_reports(id) ON DELETE CASCADE,
  moderator_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  decision report_status NOT NULL,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE user_feedback (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  category text NOT NULL,
  message text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE support_tickets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  station_id uuid REFERENCES charging_stations(id) ON DELETE SET NULL,
  subject text NOT NULL,
  message text NOT NULL,
  status text NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- =====================
-- 7. PLATFORM & AUDIT
-- =====================
CREATE TABLE audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  action text NOT NULL,
  entity_type text NOT NULL,
  entity_id text,
  request_id text,
  metadata_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at DESC);

CREATE TABLE feature_flags (
  key text PRIMARY KEY,
  enabled boolean NOT NULL DEFAULT false,
  description text,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE app_configuration (
  key text PRIMARY KEY,
  value_json jsonb NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE integration_settings (
  operator_id uuid PRIMARY KEY REFERENCES operators(id) ON DELETE CASCADE,
  polling_interval_seconds integer NOT NULL DEFAULT 300 CHECK (polling_interval_seconds >= 30),
  rate_limit_rpm integer NOT NULL DEFAULT 60 CHECK (rate_limit_rpm > 0),
  raw_payload_storage_allowed boolean NOT NULL DEFAULT false,
  enabled boolean NOT NULL DEFAULT true,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE admin_activity (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  action text NOT NULL,
  target_summary text,
  created_at timestamptz NOT NULL DEFAULT now()
);
