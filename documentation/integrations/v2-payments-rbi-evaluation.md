# V2 Payments, UPI, Settlement & RBI PA Evaluation (`SPEC.md` §10)

> **Status:** Partner-gated blueprint only. **Live payments remain disabled (`DisabledPaymentsAdapter`).** All regulatory items carry `[TBD: REQUIRES HUMAN VERIFICATION]`.

## Critical Regulatory Warning
Having a **Razorpay or Cashfree merchant API key does NOT by itself authorize collecting customer funds on behalf of third-party CPOs**. Under Reserve Bank of India (RBI) Payment Aggregator (PA) guidelines and nodal/escrow settlement rules, splitting/holding funds for CPOs requires legal review and either:
1. Direct CPO-merchant settlement (user pays CPO directly / CPO owns merchant account), OR
2. Approved split-settlement/Route product via an RBI-authorized PA under written tri-party agreements, OR
3. Open-network UPI orchestration (e.g., **Unified Bharat e-Charge / Beckn** once pilot completion rates stabilize).

## Gateway Comparison Checklist (To Verify With Commercial Sales Before V2)
| Criterion | Razorpay (Route / UPI) | Cashfree (Easy Split / UPI) |
|---|---|---|
| UPI intent / AutoPay pre-auth | Supported (verify EV MCC approval) | Supported (verify EV MCC approval) |
| Third-party split settlement eligibility | Requires PA compliance review & onboarding approval | Requires PA compliance review & onboarding approval |
| Webhook signing | HMAC-SHA256 header | HMAC-SHA256 header |
| Refunds & reconciliation | Automated + manual API | Automated + manual API |
| GST invoicing | Must confirm CPO vs platform tax invoice responsibility `[TBD: REQUIRES HUMAN VERIFICATION]` | Same |

## Required Execution Order (Never Trust Client Success Screens)
`Capability check → Operator authorization → Idempotent payment creation → Signed webhook verification → Active session monitoring → Reconcile → GST receipt`.
