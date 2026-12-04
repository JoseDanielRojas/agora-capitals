/**
 * @agora/diagnostic — placeholder until spec 002 lands.
 *
 * The question schema, formulas and classifier are implemented in spec 002.
 * Classification thresholds are business configuration stored in the DB
 * (`classification_rules`), never hard-coded here (constitution §I.4).
 */

/** Possible diagnostic outcomes; mirrors the `diagnostic_result` DB enum. */
export const DIAGNOSTIC_RESULTS = ["not_ready", "preparing", "ready"] as const;

export type DiagnosticResult = (typeof DIAGNOSTIC_RESULTS)[number];

export function isDiagnosticResult(value: unknown): value is DiagnosticResult {
  return typeof value === "string" && (DIAGNOSTIC_RESULTS as readonly string[]).includes(value);
}
