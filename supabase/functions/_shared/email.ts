import { escapeHtml } from "./http.ts";

export interface EmailContent {
  to: string;
  subject: string;
  heading: string;
  lines: string[];
}

/**
 * Sends a transactional email through Resend's REST API.
 * All dynamic text is HTML-escaped; recipients are always resolved
 * server-side by the caller of this helper.
 */
export async function sendEmail(email: EmailContent): Promise<{ sent: boolean; reason?: string }> {
  const apiKey = Deno.env.get("RESEND_API_KEY");
  const from = Deno.env.get("EMAIL_FROM");
  if (!apiKey || !from) {
    console.warn("Email skipped: RESEND_API_KEY / EMAIL_FROM not configured");
    return { sent: false, reason: "email not configured" };
  }

  const subject = email.subject.replace(/[\r\n]+/g, " ").slice(0, 200);
  const html = `<!doctype html>
<html><body style="font-family:Arial,Helvetica,sans-serif;color:#1f2937;line-height:1.5">
  <h2 style="color:#1E3A8A">${escapeHtml(email.heading)}</h2>
  ${email.lines.map((l) => `<p>${escapeHtml(l)}</p>`).join("\n  ")}
  <hr style="border:none;border-top:1px solid #e5e7eb;margin-top:24px">
  <p style="font-size:12px;color:#6b7280">You are receiving this because you have a LawLink account.</p>
</body></html>`;

  const res = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: { Authorization: `Bearer ${apiKey}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      from,
      to: [email.to],
      subject,
      html,
      text: [email.heading, ...email.lines].join("\n\n"),
    }),
  });

  if (!res.ok) {
    console.error("Resend error", res.status, await res.text());
    return { sent: false, reason: `resend ${res.status}` };
  }
  return { sent: true };
}
