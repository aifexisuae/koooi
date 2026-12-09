// Payment provider registry (doc 06: providers are replaceable). Each
// provider creates a checkout session for a payment, verifies the signature
// of its webhook bodies and turns them into one normalised event shape. The
// database (record_payment_event) decides what an event does; nothing here
// marks an order paid. Only the mock provider exists until the owner
// approves a real one (test mode first). Raw card details never pass here.

export type PaymentStart = {
  paymentId: string;
  amountMinor: number;
  currency: string;
  orderRef: string;
};

export type NormalisedEvent = {
  eventId: string;
  type: "payment.captured" | "payment.failed" | "refund.succeeded" | "refund.failed" | string;
  paymentId: string | null;
  refundId: string | null;
  providerRef: string | null;
  amountMinor: number | null;
  currency: string | null;
};

export interface PaymentProvider {
  id: string;
  /** Opens a provider session; returns its reference and what the client needs. */
  createSession(start: PaymentStart): Promise<{ providerRef: string; client: Record<string, unknown> }>;
  /** Asks the provider to refund part or all of a captured payment. */
  createRefund(refund: { refundId: string; paymentRef: string | null; amountMinor: number; currency: string }): Promise<{ providerRef: string }>;
  /** True only if the raw body carries a valid signature. */
  verify(rawBody: string, headers: Headers): Promise<boolean>;
  parse(rawBody: string): NormalisedEvent | null;
}

const enc = new TextEncoder();

export async function hmacSha256Hex(secret: string, message: string): Promise<string> {
  const key = await crypto.subtle.importKey("raw", enc.encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  const sig = await crypto.subtle.sign("HMAC", key, enc.encode(message));
  return [...new Uint8Array(sig)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

export async function sha256Hex(message: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", enc.encode(message));
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

function timingSafeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

export const MOCK_SIGNATURE_HEADER = "x-koooi-mock-signature";

// Test-only provider: no external account, no real money. Its "webhook" is
// signed with PAYMENTS_MOCK_SECRET the same way a real provider would sign.
export function mockProvider(secret: string): PaymentProvider {
  return {
    id: "mock",
    createSession(start) {
      return Promise.resolve({
        providerRef: `mock_${start.paymentId}`,
        client: { mode: "mock", amount_minor: start.amountMinor, currency: start.currency, order_ref: start.orderRef },
      });
    },
    createRefund(refund) {
      return Promise.resolve({ providerRef: `mock_rf_${refund.refundId}` });
    },
    async verify(rawBody, headers) {
      const given = headers.get(MOCK_SIGNATURE_HEADER) ?? "";
      if (!secret || !given) return false;
      return timingSafeEqual(await hmacSha256Hex(secret, rawBody), given.toLowerCase());
    },
    parse(rawBody) {
      try {
        const e = JSON.parse(rawBody);
        if (typeof e?.id !== "string" || typeof e?.type !== "string") return null;
        return {
          eventId: e.id,
          type: e.type,
          paymentId: typeof e.payment_id === "string" ? e.payment_id : null,
          refundId: typeof e.refund_id === "string" ? e.refund_id : null,
          providerRef: typeof e.provider_ref === "string" ? e.provider_ref : null,
          amountMinor: Number.isInteger(e.amount_minor) ? e.amount_minor : null,
          currency: typeof e.currency === "string" ? e.currency : null,
        };
      } catch {
        return null;
      }
    },
  };
}

export function getProvider(id: string): PaymentProvider | null {
  if (id === "mock") return mockProvider(Deno.env.get("PAYMENTS_MOCK_SECRET") ?? "");
  return null;
}
