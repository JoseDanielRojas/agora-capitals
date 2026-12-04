/**
 * Content-Security-Policy builder (AC-001.9). Pure function so it is unit tested.
 *
 * - Scripts: only same-origin scripts carrying the per-request nonce
 *   ('strict-dynamic' lets those load their own chunks).
 * - Styles: 'unsafe-inline' is allowed because UI primitives set inline `style`
 *   attributes, which nonces cannot cover. Style injection is low risk compared
 *   with script injection.
 * - Frames: TradingView widgets and Cal.com (specs 006/002). Add the payment
 *   gateway's origin here once it is chosen (open decision, ADR-0004).
 * - frame-ancestors 'none': the app can never be framed (clickjacking).
 */
export interface CspOptions {
  nonce: string;
  supabaseUrl: string;
  isDev: boolean;
}

export const FRAME_SOURCES = [
  "https://s.tradingview.com",
  "https://www.tradingview-widget.com",
  "https://cal.com",
  "https://app.cal.com",
] as const;

export function buildCsp({ nonce, supabaseUrl, isDev }: CspOptions): string {
  const supabase = new URL(supabaseUrl);
  const supabaseWs = `${supabase.protocol === "https:" ? "wss:" : "ws:"}//${supabase.host}`;

  const directives: Record<string, string[]> = {
    "default-src": ["'self'"],
    "script-src": [
      "'self'",
      `'nonce-${nonce}'`,
      "'strict-dynamic'",
      ...(isDev ? ["'unsafe-eval'"] : []),
    ],
    "style-src": ["'self'", "'unsafe-inline'"],
    "img-src": ["'self'", "blob:", "data:"],
    "font-src": ["'self'"],
    "connect-src": ["'self'", supabase.origin, supabaseWs],
    "frame-src": [...FRAME_SOURCES],
    "object-src": ["'none'"],
    "base-uri": ["'self'"],
    "form-action": ["'self'"],
    "frame-ancestors": ["'none'"],
  };

  const policy = Object.entries(directives).map(([name, values]) => `${name} ${values.join(" ")}`);
  if (!isDev) policy.push("upgrade-insecure-requests");
  return policy.join("; ");
}

/** 128-bit random nonce, base64-encoded. Works in the Edge and Node runtimes. */
export function createNonce(): string {
  const bytes = new Uint8Array(16);
  crypto.getRandomValues(bytes);
  return btoa(String.fromCharCode(...bytes));
}
