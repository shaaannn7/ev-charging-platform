import type { OtpDeliveryAdapter, OtpDeliveryResult } from '@evplatform/shared-types';
import { redactPhone } from '../common/crypto.js';

/**
 * Labelled SANDBOX OTP delivery adapter (SPEC.md §0 rule 5, §9).
 * Refused in production by assertProductionSafe().
 * Keeps last code strictly in-memory for local/test harness verification only — never logged plaintext.
 */
export class SandboxOtpDeliveryAdapter implements OtpDeliveryAdapter {
  readonly providerName = 'sandbox';
  readonly isSandbox = true;
  private readonly lastCodeByPhone = new Map<string, string>();

  async sendOtp(phoneE164: string, code: string, _ttlSeconds: number): Promise<OtpDeliveryResult> {
    this.lastCodeByPhone.set(phoneE164, code);
    return {
      provider: 'sandbox',
      accepted: true,
      isSandbox: true,
      messageId: `sbx-${redactPhone(phoneE164)}-${Date.now()}`,
    };
  }

  /** Test/dev-only helper; NEVER exposed via production endpoints. */
  getLastCodeForTest(phoneE164: string): string | undefined {
    return this.lastCodeByPhone.get(phoneE164);
  }
}

export class UnconfiguredSmsGatewayAdapter implements OtpDeliveryAdapter {
  readonly providerName = 'sms_gateway';
  readonly isSandbox = false;

  async sendOtp(): Promise<OtpDeliveryResult> {
    throw new Error('SMS gateway adapter is not configured with real credentials yet (BLK-008).');
  }
}
