import crypto from 'node:crypto';
import type { PaymentSessionState } from '@evplatform/shared-types';

/**
 * Partner-gated V2 payment & session state machine (SPEC.md §10).
 * Non-negotiable invariants:
 *  - NEVER trust client success screens.
 *  - Verify signed webhooks via HMAC-SHA256 + timingSafeEqual.
 *  - Require idempotency keys on payment creation.
 *  - Order: capability check -> operator auth -> idempotent payment -> signed webhook -> reconcile -> receipt.
 */
const ALLOWED_TRANSITIONS: Record<PaymentSessionState, ReadonlySet<PaymentSessionState>> = {
  PENDING: new Set(['AUTHORIZED', 'FAILED', 'CANCELLED']),
  AUTHORIZED: new Set(['ACTIVE', 'CANCELLED', 'FAILED', 'REFUND_PENDING']),
  ACTIVE: new Set(['COMPLETED', 'FAILED', 'REFUND_PENDING']),
  COMPLETED: new Set(['REFUND_PENDING']),
  FAILED: new Set(['REFUND_PENDING']),
  CANCELLED: new Set([]),
  REFUND_PENDING: new Set(['CANCELLED', 'COMPLETED']),
};

export function transitionPaymentSessionState(
  current: PaymentSessionState,
  next: PaymentSessionState,
): PaymentSessionState {
  if (!ALLOWED_TRANSITIONS[current].has(next)) {
    throw new Error(`INVALID_STATE_TRANSITION: ${current} -> ${next}`);
  }
  return next;
}

export function verifyWebhookSignatureHmac(
  rawBody: string | Buffer,
  suppliedSignatureHex: string,
  webhookSecret: string,
): boolean {
  if (!suppliedSignatureHex || !webhookSecret || !/^[0-9a-f]+$/i.test(suppliedSignatureHex)) {
    return false;
  }
  const expectedHex = crypto.createHmac('sha256', webhookSecret).update(rawBody).digest('hex');
  if (expectedHex.length !== suppliedSignatureHex.length) return false;
  return crypto.timingSafeEqual(Buffer.from(expectedHex, 'hex'), Buffer.from(suppliedSignatureHex, 'hex'));
}

export interface PaymentGatewayAdapter {
  readonly providerKey: string;
  readonly isLiveAuthorized: boolean;
  createAuthorizedOrder(input: {
    idempotencyKey: string;
    amountPaise: number;
    currency: 'INR';
    operatorId: string;
  }): Promise<{ providerOrderId: string; state: 'PENDING' }>;
}

export class DisabledPaymentsAdapter implements PaymentGatewayAdapter {
  readonly providerKey = 'disabled';
  readonly isLiveAuthorized = false;
  async createAuthorizedOrder(
    _input: Parameters<PaymentGatewayAdapter['createAuthorizedOrder']>[0],
  ): Promise<{ providerOrderId: string; state: 'PENDING' }> {
    throw new Error('PAYMENTS_PARTNER_GATED: Live payments disabled until authorized credentials and RBI PA sign-off exist.');
  }
}
