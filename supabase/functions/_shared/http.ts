// Shared HTTP helpers for LawLink Edge Functions.

/** Error that maps directly to an HTTP status + safe client-facing message. */
export class HttpError extends Error {
  constructor(public readonly status: number, message: string) {
    super(message);
  }
}

/**
 * Turns one ALLOWED_ORIGINS entry into a matcher. Entries are exact origins
 * (`https://lawlink.netlify.app`) or contain `*`, which matches one run of
 * lowercase letters and digits with single hyphens (`42`, `pr-42`) — enough
 * for Netlify deploy previews (`https://deploy-preview-*--lawlink.netlify.app`)
 * but never a dot, slash, port or `--`, so `*` cannot reach another domain or
 * another Netlify site.
 */
export function originMatcher(entry: string): (origin: string) => boolean {
  if (!entry.includes("*")) return (origin) => origin === entry;
  const escaped = entry.split("*").map((part) => part.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"));
  const pattern = new RegExp(`^${escaped.join("[a-z0-9]+(?:-[a-z0-9]+)*")}$`);
  return (origin) => pattern.test(origin);
}

export function parseAllowedOrigins(value: string | undefined): Array<(origin: string) => boolean> {
  return (value ?? "")
    .split(",")
    .map((o) => o.trim())
    .filter(Boolean)
    .map(originMatcher);
}

const allowedOrigins = parseAllowedOrigins(Deno.env.get("ALLOWED_ORIGINS"));

export function isAllowedOrigin(
  origin: string,
  matchers: Array<(origin: string) => boolean> = allowedOrigins,
): boolean {
  return matchers.some((matches) => matches(origin));
}

/**
 * CORS headers with an explicit origin allow-list (ALLOWED_ORIGINS secret).
 * Unknown browser origins get no Access-Control-Allow-Origin header, so the
 * browser blocks the response. Native mobile apps send no Origin and are
 * unaffected — they are still protected by JWT verification.
 */
export function corsHeaders(req: Request): Record<string, string> {
  const headers: Record<string, string> = {
    "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Vary": "Origin",
  };
  const origin = req.headers.get("Origin");
  if (origin && isAllowedOrigin(origin)) {
    headers["Access-Control-Allow-Origin"] = origin;
  }
  return headers;
}

export function jsonResponse(req: Request, status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders(req), "Content-Type": "application/json" },
  });
}

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function requireUuid(value: unknown, field: string): string {
  if (typeof value !== "string" || !UUID_RE.test(value)) {
    throw new HttpError(400, `${field} must be a UUID`);
  }
  return value;
}

/** Escapes text for safe interpolation into HTML (emails). */
export function escapeHtml(value: unknown): string {
  return String(value ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

export function truncate(text: string, max: number): string {
  return text.length <= max ? text : `${text.slice(0, max - 1)}…`;
}
