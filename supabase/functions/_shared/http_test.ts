import { escapeHtml, isAllowedOrigin, parseAllowedOrigins, requireUuid, truncate } from "./http.ts";

// Tiny local asserts keep the test free of extra dependencies.
function assert(condition: boolean, message = "expected true"): void {
  if (!condition) throw new Error(message);
}
function assertFalse(condition: boolean): void {
  assert(!condition, "expected false");
}

const matchers = parseAllowedOrigins(
  "http://localhost:3000, https://lawlink.netlify.app,https://deploy-preview-*--lawlink.netlify.app",
);

Deno.test("exact origins are allowed", () => {
  assert(isAllowedOrigin("http://localhost:3000", matchers));
  assert(isAllowedOrigin("https://lawlink.netlify.app", matchers));
});

Deno.test("deploy-preview wildcard matches one label segment only", () => {
  assert(isAllowedOrigin("https://deploy-preview-42--lawlink.netlify.app", matchers));
  assertFalse(isAllowedOrigin("https://deploy-preview-42.evil.com--lawlink.netlify.app", matchers));
  assertFalse(isAllowedOrigin("https://deploy-preview---lawlink.netlify.app.evil.com", matchers));
  assertFalse(isAllowedOrigin("https://deploy-preview-1--lawlink.netlify.app:8443", matchers));
  // `--` separates Netlify site names, so it can never come from the wildcard.
  assertFalse(isAllowedOrigin("https://deploy-preview-1--evil--lawlink.netlify.app", matchers));
});

Deno.test("unknown and look-alike origins are rejected", () => {
  assertFalse(isAllowedOrigin("https://evil.com", matchers));
  assertFalse(isAllowedOrigin("https://lawlink.netlify.app.evil.com", matchers));
  assertFalse(isAllowedOrigin("https://lawlinkxnetlify.app", matchers)); // dot is literal
  assertFalse(isAllowedOrigin("http://localhost:3000", parseAllowedOrigins(undefined)));
});

Deno.test("helpers", () => {
  assert(escapeHtml(`<a href="x">'&'</a>`) === "&lt;a href=&quot;x&quot;&gt;&#39;&amp;&#39;&lt;/a&gt;");
  assert(truncate("abcdef", 4) === "abc…");
  assert(requireUuid("aaaaaaaa-0000-0000-0000-000000000001", "id").length === 36);
});
