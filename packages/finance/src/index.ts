/**
 * @agora/finance — placeholder until spec 007 lands.
 *
 * Money is always integer minor units plus an ISO 4217 currency code
 * (constitution §III.23). Never floats.
 */

export interface Money {
  /** Integer amount in minor units (e.g. céntimos). */
  readonly amountMinor: bigint;
  /** ISO 4217 code, e.g. "CRC" or "USD". */
  readonly currency: string;
}

/** Adds two amounts of the same currency. Throws on a currency mismatch. */
export function addMoney(a: Money, b: Money): Money {
  if (a.currency !== b.currency) {
    throw new Error(`Currency mismatch: ${a.currency} vs ${b.currency}`);
  }
  return { amountMinor: a.amountMinor + b.amountMinor, currency: a.currency };
}
