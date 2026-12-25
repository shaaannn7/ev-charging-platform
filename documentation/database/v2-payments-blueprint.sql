-- V2 BLUEPRINT ONLY — DO NOT APPLY TO V1 DATABASE (SPEC.md §5, §10, Phase 14).
-- Partner-gated until authorized CPO credentials & RBI PA legal clearance exist.

CREATE TYPE payment_session_state AS ENUM (
  'PENDING', 'AUTHORIZED', 'ACTIVE', 'COMPLETED', 'FAILED', 'CANCELLED', 'REFUND_PENDING'
);

CREATE TABLE charging_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  station_id uuid NOT NULL REFERENCES charging_stations(id) ON DELETE RESTRICT,
  evse_id uuid NOT NULL REFERENCES evses(id) ON DELETE RESTRICT,
  operator_id uuid NOT NULL REFERENCES operators(id) ON DELETE RESTRICT,
  idempotency_key text NOT NULL UNIQUE,
  external_session_id text,
  state payment_session_state NOT NULL DEFAULT 'PENDING',
  energy_kwh numeric(10,3),
  started_at timestamptz,
  ended_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE session_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id uuid NOT NULL REFERENCES charging_sessions(id) ON DELETE CASCADE,
  from_state payment_session_state,
  to_state payment_session_state NOT NULL,
  source text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id uuid NOT NULL REFERENCES charging_sessions(id) ON DELETE RESTRICT,
  provider_key text NOT NULL,
  provider_order_id text NOT NULL,
  idempotency_key text NOT NULL UNIQUE,
  amount_paise integer NOT NULL CHECK (amount_paise >= 0),
  currency char(3) NOT NULL DEFAULT 'INR',
  state payment_session_state NOT NULL DEFAULT 'PENDING',
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (provider_key, provider_order_id)
);

CREATE TABLE refunds (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id uuid NOT NULL REFERENCES payments(id) ON DELETE RESTRICT,
  amount_paise integer NOT NULL CHECK (amount_paise > 0),
  reason text NOT NULL,
  provider_refund_id text,
  state payment_session_state NOT NULL DEFAULT 'REFUND_PENDING',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE payment_webhooks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_key text NOT NULL,
  event_id text NOT NULL,
  signature_verified boolean NOT NULL,
  received_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (provider_key, event_id)
);

CREATE TABLE receipts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id uuid NOT NULL UNIQUE REFERENCES payments(id) ON DELETE RESTRICT,
  receipt_number text NOT NULL UNIQUE,
  gst_breakdown_json jsonb NOT NULL,
  issued_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE settlement_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  operator_id uuid NOT NULL REFERENCES operators(id) ON DELETE RESTRICT,
  payment_id uuid NOT NULL REFERENCES payments(id) ON DELETE RESTRICT,
  gross_paise integer NOT NULL,
  commission_paise integer NOT NULL,
  net_operator_paise integer NOT NULL,
  settled_at timestamptz
);
