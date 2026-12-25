# Database Retention & Privacy Policy Schedule (`SPEC.md` §5, §9)

> **Engineering baseline — legal counsel must review retention windows against Indian DPDP Act, tax, and e-commerce rules before production launch (`[TBD: REQUIRES HUMAN VERIFICATION]`).**

| Table | Category | Retention Policy | Erasure / Anonymization on `DELETE /api/v1/auth/account` |
|---|---|---|---|
| `users` | Identity | Active + 30d grace (if soft-deleted) | Hard-delete PII (`phone_e164`, `full_name`, `email`) or purge row |
| `user_devices` | Identity | Active + 90d after revocation | Deleted via cascade |
| `user_sessions` | Identity | 30d after expiry/revocation | Deleted via cascade |
| `otp_verification_attempts` | Identity | **7 days** (abuse/rate-limit forensic window; hashed only, never plaintext OTP) | Purge phone digest on erasure request after fraud window |
| `user_preferences` | Identity | While account active | Deleted via cascade |
| `roles`, `permissions`, `role_permissions` | RBAC | Indefinite (config) | N/A |
| `user_roles` | RBAC | While granted | Deleted via cascade |
| `manufacturers`, `vehicle_models`, `vehicle_variants`, `vehicles`, `connector_standards`, `vehicle_connectors`, `vehicle_specification_sources` | Catalog | Indefinite (soft-deprecate via `DEPRECATED` / `deleted_at`) | N/A |
| `user_vehicles` | Garage | While account active | Deleted via cascade |
| `pilot_regions`, `operators` | Charging | Indefinite | N/A |
| `provider_credentials` | Secrets | Active only (encrypted AES-256-GCM; rotate on change) | Delete immediately on offboarding |
| `charging_stations`, `evses`, `connectors`, `tariffs`, `tariff_components`, `station_operating_hours`, `charging_access_restrictions` | Charging | Indefinite (soft delete `deleted_at` for audit) | N/A |
| `provider_locations`, `station_provider_mappings`, `station_merge_candidates` | Charging | Indefinite (audit of dedup decisions) | N/A |
| `provider_raw_payloads` | Raw | **30 days** max — stored **only** when `storage_allowed=true` per contract/privacy rules | N/A |
| `availability_current` | Quality | Current snapshot only | N/A |
| `availability_history` | Quality | **90 days** hot (archive/aggregate thereafter) | N/A |
| `provider_sync_logs` | Quality | **180 days** | N/A |
| `provider_health` | Quality | Current state | N/A |
| `data_quality_events` | Quality | **180 days** after `resolved_at` | N/A |
| `saved_stations` | Community | While account active | Deleted via cascade |
| `user_reports` | Community | Retain anonymized station impact indefinitely | Deleted/anonymized (`user_id` cascade or anonymized snapshot per moderation rules) |
| `report_evidence` | Community | **180 days** after report resolution (S3 object + row deleted together; EXIF stripped at upload) | Delete associated S3 object + row |
| `report_moderation` | Community | **3 years** (moderation audit trail) | Reassign/restrict `moderator_id` |
| `user_feedback` | Community | **1 year** | `user_id` set `NULL` |
| `support_tickets` | Support | **2 years** after closure | Deleted via cascade (or redact PII) |
| `audit_logs`, `admin_activity` | Platform | **3 years** immutable append-only (no PII/secrets inside `metadata_json`) | `actor_user_id` set `NULL` |
| `feature_flags`, `app_configuration`, `integration_settings` | Platform | Indefinite | N/A |
| V1.5 `saved_routes`, `route_searches`, `route_stops`, `route_estimates` | V1.5 blueprint | `saved_routes` active; `route_searches` **30 days** | Cascade delete |
| V2 `charging_sessions`, `session_events`, `payments`, `refunds`, `payment_webhooks`, `receipts`, `settlement_records` | V2 blueprint | **8 years** (verify Indian GST/accounting statutory rule `[TBD: REQUIRES HUMAN VERIFICATION]`) | Retain tax-required invoice refs only |
