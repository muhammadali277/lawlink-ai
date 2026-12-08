/**
 * notify — the single, server-authoritative entry point for user-facing
 * notifications (in-app row + push + email).
 *
 * Clients send only an EVENT and the id of the record it concerns:
 *
 *   { "event": "appointment.requested",      "appointment_id": "<uuid>" }  // caller = client
 *   { "event": "appointment.status_changed", "appointment_id": "<uuid>" }  // caller = lawyer
 *   { "event": "chat.message",               "message_id":     "<uuid>" }  // caller = sender
 *
 * The function then:
 *   1. authenticates the caller from their JWT,
 *   2. loads the record with the service role and checks the caller is the
 *      party allowed to announce this event,
 *   3. derives recipients, names and emails from the database (never from the
 *      request), escapes all text, and fans out to in-app / push / email,
 *   4. is idempotent per (recipient, type, record) so replaying a request
 *      cannot spam anyone.
 *
 * Schema contract (implemented in the Phase 1 migrations):
 *   appointments(id, client_id, lawyer_id, appointment_date, slot_time, status)
 *   messages(id, conversation_id, sender_id, receiver_id, content, created_at)
 *   conversations(id, client_id, lawyer_id)
 *   profiles(id, name) · device_tokens(user_id, fcm_token UNIQUE, platform)
 *   notifications(id, user_id, title, body, type, related_id, is_read, created_at)
 */
import type { SupabaseClient, User } from "@supabase/supabase-js";

import { sendEmail } from "../_shared/email.ts";
import { corsHeaders, HttpError, jsonResponse, requireUuid, truncate } from "../_shared/http.ts";
import { sendPushToUser } from "../_shared/push.ts";
import { adminClient, getCaller, getProfileName, getUserEmail } from "../_shared/supabase.ts";

type NotifyEvent =
  | { event: "appointment.requested"; appointmentId: string }
  | { event: "appointment.status_changed"; appointmentId: string }
  | { event: "chat.message"; messageId: string };

/** Chat pushes are only accepted for messages this recent (blocks replays). */
const CHAT_MESSAGE_MAX_AGE_MS = 5 * 60 * 1000;

function parseEvent(raw: unknown): NotifyEvent {
  if (!raw || typeof raw !== "object") throw new HttpError(400, "JSON body required");
  const body = raw as Record<string, unknown>;
  switch (body.event) {
    case "appointment.requested":
    case "appointment.status_changed":
      return { event: body.event, appointmentId: requireUuid(body.appointment_id, "appointment_id") };
    case "chat.message":
      return { event: "chat.message", messageId: requireUuid(body.message_id, "message_id") };
    default:
      throw new HttpError(400, "Unknown event");
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

interface AppointmentRow {
  id: string;
  client_id: string;
  lawyer_id: string;
  appointment_date: string;
  slot_time: string | null;
  status: string;
}

async function loadAppointment(admin: SupabaseClient, id: string): Promise<AppointmentRow> {
  const { data, error } = await admin
    .from("appointments")
    .select("id, client_id, lawyer_id, appointment_date, slot_time, status")
    .eq("id", id)
    .maybeSingle();
  if (error) throw error;
  if (!data) throw new HttpError(404, "Appointment not found");
  return data as AppointmentRow;
}

/**
 * Inserts the in-app notification unless an identical one already exists.
 * Returns false when it was a duplicate (so callers skip push/email too).
 */
async function createInAppOnce(
  admin: SupabaseClient,
  n: { userId: string; type: string; relatedId: string; title: string; body: string },
): Promise<boolean> {
  const { data: existing, error: lookupError } = await admin
    .from("notifications")
    .select("id")
    .eq("user_id", n.userId)
    .eq("type", n.type)
    .eq("related_id", n.relatedId)
    .limit(1);
  if (lookupError) throw lookupError;
  if (existing && existing.length > 0) return false;

  const { error } = await admin.from("notifications").insert({
    user_id: n.userId,
    type: n.type,
    related_id: n.relatedId,
    title: n.title,
    body: n.body,
  });
  if (error) {
    // Unique (user_id, type, related_id) index → a concurrent duplicate request won the race.
    if (error.code === "23505") return false;
    throw error;
  }
  return true;
}

function describeSlot(a: AppointmentRow): string {
  return a.slot_time ? `${a.appointment_date} at ${a.slot_time}` : a.appointment_date;
}

/** Runs side effects in parallel; one failing channel never blocks the others. */
async function settle(tasks: Record<string, Promise<unknown>>) {
  const names = Object.keys(tasks);
  const results = await Promise.allSettled(Object.values(tasks));
  return Object.fromEntries(results.map((r, i) => {
    if (r.status === "rejected") console.error(`${names[i]} failed`, r.reason);
    return [names[i], r.status === "fulfilled" ? r.value : "failed"];
  }));
}

// ---------------------------------------------------------------------------
// Event handlers
// ---------------------------------------------------------------------------

async function onAppointmentRequested(admin: SupabaseClient, caller: User, appointmentId: string) {
  const appt = await loadAppointment(admin, appointmentId);
  if (appt.client_id !== caller.id) throw new HttpError(403, "Not your appointment");
  if (appt.status !== "pending") throw new HttpError(409, "Appointment is not pending");

  const [clientName, lawyerName] = await Promise.all([
    getProfileName(admin, appt.client_id),
    getProfileName(admin, appt.lawyer_id),
  ]);
  const when = describeSlot(appt);
  const title = "New Appointment Request";
  const body = `${clientName} requested an appointment on ${when}.`;

  const isNew = await createInAppOnce(admin, {
    userId: appt.lawyer_id,
    type: "appointment_request",
    relatedId: appt.id,
    title,
    body,
  });
  if (!isNew) return { skipped: "already notified" };

  const [lawyerEmail, clientEmail] = await Promise.all([
    getUserEmail(admin, appt.lawyer_id),
    getUserEmail(admin, appt.client_id),
  ]);

  return await settle({
    push: sendPushToUser(admin, appt.lawyer_id, {
      title,
      body,
      data: { type: "appointment_request", appointment_id: appt.id },
    }),
    lawyerEmail: lawyerEmail
      ? sendEmail({
        to: lawyerEmail,
        subject: title,
        heading: title,
        lines: [body, "Open LawLink to approve or decline the request."],
      })
      : Promise.resolve("no email"),
    clientEmail: clientEmail
      ? sendEmail({
        to: clientEmail,
        subject: "Appointment Request Submitted",
        heading: "Your request has been sent",
        lines: [
          `Your appointment request with ${lawyerName} for ${when} has been submitted.`,
          "You will be notified as soon as the lawyer responds.",
        ],
      })
      : Promise.resolve("no email"),
  });
}

const STATUS_COPY: Record<string, { title: string; line: (lawyer: string, when: string) => string }> = {
  approved: {
    title: "Appointment Approved",
    line: (lawyer, when) => `Good news! Your appointment with ${lawyer} on ${when} has been approved.`,
  },
  rejected: {
    title: "Appointment Rejected",
    line: (lawyer, when) => `Unfortunately, your appointment with ${lawyer} on ${when} was declined.`,
  },
};

async function onAppointmentStatusChanged(admin: SupabaseClient, caller: User, appointmentId: string) {
  const appt = await loadAppointment(admin, appointmentId);
  if (appt.lawyer_id !== caller.id) throw new HttpError(403, "Not your appointment");

  const copy = STATUS_COPY[appt.status];
  if (!copy) throw new HttpError(409, `No notification for status "${appt.status}"`);

  const lawyerName = await getProfileName(admin, appt.lawyer_id);
  const body = copy.line(lawyerName, describeSlot(appt));
  const type = `appointment_${appt.status}`;

  const isNew = await createInAppOnce(admin, {
    userId: appt.client_id,
    type,
    relatedId: appt.id,
    title: copy.title,
    body,
  });
  if (!isNew) return { skipped: "already notified" };

  const clientEmail = await getUserEmail(admin, appt.client_id);

  return await settle({
    push: sendPushToUser(admin, appt.client_id, {
      title: copy.title,
      body,
      data: { type, appointment_id: appt.id },
    }),
    clientEmail: clientEmail
      ? sendEmail({ to: clientEmail, subject: copy.title, heading: copy.title, lines: [body] })
      : Promise.resolve("no email"),
  });
}

async function onChatMessage(admin: SupabaseClient, caller: User, messageId: string) {
  const { data: msg, error } = await admin
    .from("messages")
    .select("id, conversation_id, sender_id, receiver_id, content, created_at")
    .eq("id", messageId)
    .maybeSingle();
  if (error) throw error;
  if (!msg) throw new HttpError(404, "Message not found");
  if (msg.sender_id !== caller.id) throw new HttpError(403, "Not your message");

  const age = Date.now() - new Date(msg.created_at).getTime();
  if (!(age >= 0 && age <= CHAT_MESSAGE_MAX_AGE_MS)) {
    throw new HttpError(409, "Message too old to notify");
  }

  // The receiver must be the other participant of this conversation.
  const { data: conv, error: convError } = await admin
    .from("conversations")
    .select("client_id, lawyer_id")
    .eq("id", msg.conversation_id)
    .maybeSingle();
  if (convError) throw convError;
  const participants = conv ? [conv.client_id, conv.lawyer_id] : [];
  if (!participants.includes(msg.sender_id) || !participants.includes(msg.receiver_id)) {
    throw new HttpError(403, "Receiver is not part of this conversation");
  }

  const senderName = await getProfileName(admin, msg.sender_id);
  return await settle({
    push: sendPushToUser(admin, msg.receiver_id, {
      title: senderName,
      body: truncate(String(msg.content ?? ""), 140),
      data: { type: "chat_message", conversation_id: String(msg.conversation_id) },
    }),
  });
}

// ---------------------------------------------------------------------------
// HTTP entry point
// ---------------------------------------------------------------------------

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: corsHeaders(req) });
  }
  if (req.method !== "POST") {
    return jsonResponse(req, 405, { error: "Method not allowed" });
  }

  try {
    const admin = adminClient();
    const caller = await getCaller(admin, req);
    const event = parseEvent(await req.json().catch(() => null));

    let result: unknown;
    switch (event.event) {
      case "appointment.requested":
        result = await onAppointmentRequested(admin, caller, event.appointmentId);
        break;
      case "appointment.status_changed":
        result = await onAppointmentStatusChanged(admin, caller, event.appointmentId);
        break;
      case "chat.message":
        result = await onChatMessage(admin, caller, event.messageId);
        break;
    }
    return jsonResponse(req, 200, { ok: true, result });
  } catch (e) {
    if (e instanceof HttpError) {
      return jsonResponse(req, e.status, { error: e.message });
    }
    // Log details server-side only; never leak internals to the client.
    console.error("notify: unhandled error", e);
    return jsonResponse(req, 500, { error: "Internal error" });
  }
});
