# ADR-0004: Payment gateway behind an adapter; webhook-only activation

- Status: Accepted
- Date: 2026-12-03

## Context
The gateway, price, currency and billing model are undecided (D-02). It must work with AGORA's legal structure in Costa Rica and international cards. Access must unlock instantly and only on server-confirmed payment.

## Decision
Define `PaymentProvider` in `apps/web/src/server/payments`:

```ts
interface PaymentProvider {
  id: 'fake' | 'tilopay' | 'onvo' | 'stripe' | string;
  createCheckout(input: { userId: string; email: string; priceId: string; successUrl: string; cancelUrl: string }): Promise<{ url: string }>;
  verifyAndParseWebhook(req: Request): Promise<NormalizedPaymentEvent>; // throws on bad signature
}
type NormalizedPaymentEvent = {
  providerEventId: string;
  type: 'payment.succeeded' | 'payment.failed' | 'payment.refunded' | 'subscription.renewed' | 'subscription.expired';
  userId: string; providerRef: string; amountMinor: bigint; currency: string; occurredAt: Date;
};
```

A `FakePaymentProvider` drives local dev and e2e tests. Access state changes only in the webhook handler (idempotent on `providerEventId`).

## Consequences
- Development proceeds before D-02 is decided.
- Switching gateways later is a new adapter, not a rewrite.
