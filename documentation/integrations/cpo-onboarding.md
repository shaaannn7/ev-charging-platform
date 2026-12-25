# CPO & Aggregator Onboarding Guide (`SPEC.md` §6, §9)

> **Scope:** Data ingestion & discovery onboarding for V1 (`OCPI 2.2.1` or adapter-mapped REST feed). **We do not operate an OCPP server.** Live session start/stop and payment settlement remain partner-gated in V2.

## Supported Integration Paths
1. **OCPI 2.2.1 (Preferred — V1 Modules):**
   - `versions` (`/ocpi/versions`)
   - `credentials` (`Authorization: Token <Base64>` handshake per OCPI 2.2.1)
   - `locations` (with EVSEs, connectors, power/voltage, `last_updated`, opening hours, access restrictions)
   - `tariffs` (`currency`, `elements.price_components`, validity window)
   - *V2 additions (partner-gated):* `tokens`, `sessions`, `commands`, `cdrs`.
2. **Custom CPO / Aggregator Adapter:** Implements `ChargingProviderAdapter` (`packages/shared-types`).
3. **Structured Verified Import / Admin Entry:** For small/pilot operators lacking APIs yet (explicit provenance required).

## Required Onboarding Checklist
- [ ] Signed data-sharing & accuracy terms (`[TBD: REQUIRES HUMAN VERIFICATION]`).
- [ ] Confirmation of whether **raw provider payloads** may be stored (defaults to `raw_payload_storage_allowed = false`).
- [ ] Sandbox credentials exchanged securely (stored encrypted via AES-256-GCM in `provider_credentials`; **never** in Git, email, or logs).
- [ ] Explicit HTTPS outbound endpoint allowlist (no private IPs, redirects rejected).
- [ ] Mapping review for unknown connector codes (never silently coerced to `CCS2`) and unknown statuses (never coerced to `AVAILABLE`).
- [ ] Agree polling interval & rate limits (`integration_settings`) + circuit-breaker contact escalation.
- [ ] Verify battery swap sites publish `service_type = BATTERY_SWAP` separately from plug connectors.
