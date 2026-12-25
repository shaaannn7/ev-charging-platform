import crypto from 'node:crypto';
import { describe, expect, it } from 'vitest';
import { planEvRoute } from '../src/routes/route-planner.service.js';
import {
  DisabledPaymentsAdapter,
  transitionPaymentSessionState,
  verifyWebhookSignatureHmac,
} from '../src/payments/v2-payments.js';

describe('Phase 13 — V1.5 Route Planning (Journey 4 & Energy Estimates)', () => {
  it('plans compatible stop along Jaipur-Kota corridor and labels every figure isEstimate: true', () => {
    const plan = planEvRoute({
      originLabel: 'Jaipur',
      destinationLabel: 'Kota',
      distanceKm: 250,
      usableKwh: 30,
      startSocPct: 80,
      minBufferSocPct: 15,
      arrivalSocPct: 20,
      whPerKm: 135,
      elevationGainM: 120,
      candidates: [
        { stationId: 'incompat', name: 'Bad Plug', kmFromOrigin: 130, compatibleMaxKw: 0, tariffPerKwhInr: 15, freshnessStatus: 'LIVE' },
        { stationId: 'ok-1', name: 'Midpoint DC', kmFromOrigin: 120, compatibleMaxKw: 50, tariffPerKwhInr: 18, freshnessStatus: 'RECENTLY_UPDATED' },
      ],
    });

    expect(plan.isEstimate).toBe(true);
    expect(plan.estimatedStops).toHaveLength(1);
    expect(plan.estimatedStops[0]!.stationId).toBe('ok-1');
    expect(plan.estimatedStops[0]!.isEstimate).toBe(true);
    expect(plan.estimatedArrivalSocPct).toBeGreaterThanOrEqual(20);
    expect(plan.estimatedTotalCostInr).toBeGreaterThan(0);
    expect(plan.disclaimer).toMatch(/estimates/i);
  });

  it('throws when no compatible charger is within safe SoC buffer', () => {
    expect(() =>
      planEvRoute({
        originLabel: 'A',
        destinationLabel: 'B',
        distanceKm: 300,
        usableKwh: 20,
        startSocPct: 50,
        minBufferSocPct: 15,
        arrivalSocPct: 20,
        whPerKm: 150,
        candidates: [{ stationId: 'too-far', name: 'Too Far', kmFromOrigin: 250, compatibleMaxKw: 50, tariffPerKwhInr: 18, freshnessStatus: 'LIVE' }],
      }),
    ).toThrow(/NO_COMPATIBLE_CHARGER_IN_RANGE/);
  });
});

describe('Phase 14 — V2 Payments Webhook Signature & State Machine', () => {
  it('verifies HMAC-SHA256 webhook signatures strictly using constant-time compare', () => {
    const secret = 'test_webhook_secret_only';
    const body = JSON.stringify({ eventId: 'evt_1', status: 'AUTHORIZED' });
    const sig = crypto.createHmac('sha256', secret).update(body).digest('hex');

    expect(verifyWebhookSignatureHmac(body, sig, secret)).toBe(true);
    expect(verifyWebhookSignatureHmac(body, sig.replace(/^./, sig[0] === 'a' ? 'b' : 'a'), secret)).toBe(false);
    expect(verifyWebhookSignatureHmac(body + ' ', sig, secret)).toBe(false);
    expect(verifyWebhookSignatureHmac(body, 'not-hex!', secret)).toBe(false);
    expect(verifyWebhookSignatureHmac(body, '', secret)).toBe(false);
  });

  it('enforces valid state transitions and blocks illegal jumps', async () => {
    expect(transitionPaymentSessionState('PENDING', 'AUTHORIZED')).toBe('AUTHORIZED');
    expect(transitionPaymentSessionState('AUTHORIZED', 'ACTIVE')).toBe('ACTIVE');
    expect(transitionPaymentSessionState('ACTIVE', 'COMPLETED')).toBe('COMPLETED');
    expect(transitionPaymentSessionState('COMPLETED', 'REFUND_PENDING')).toBe('REFUND_PENDING');

    expect(() => transitionPaymentSessionState('PENDING', 'COMPLETED')).toThrow(/INVALID_STATE_TRANSITION/);
    expect(() => transitionPaymentSessionState('CANCELLED', 'ACTIVE')).toThrow(/INVALID_STATE_TRANSITION/);

    const adapter = new DisabledPaymentsAdapter();
    expect(adapter.isLiveAuthorized).toBe(false);
    await expect(
      adapter.createAuthorizedOrder({ idempotencyKey: 'k1', amountPaise: 10000, currency: 'INR', operatorId: 'op' }),
    ).rejects.toThrow(/PAYMENTS_PARTNER_GATED/);
  });
});
