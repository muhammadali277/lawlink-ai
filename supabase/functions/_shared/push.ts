import type { SupabaseClient } from "@supabase/supabase-js";
import { type App, cert, getApps, initializeApp } from "firebase-admin/app";
import { getMessaging } from "firebase-admin/messaging";

let firebaseApp: App | null = null;

function getFirebaseApp(): App | null {
  if (firebaseApp) return firebaseApp;

  const raw = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
  if (!raw) {
    console.warn("Push skipped: FIREBASE_SERVICE_ACCOUNT not configured");
    return null;
  }
  const sa = JSON.parse(raw);
  firebaseApp = getApps()[0] ?? initializeApp({
    credential: cert({
      projectId: sa.project_id,
      clientEmail: sa.client_email,
      privateKey: String(sa.private_key).replace(/\\n/g, "\n"),
    }),
  });
  return firebaseApp;
}

/** FCM error codes meaning the token will never work again. */
const DEAD_TOKEN_CODES = new Set([
  "messaging/registration-token-not-registered",
  "messaging/invalid-registration-token",
]);

export interface PushContent {
  title: string;
  body: string;
  /** String-only key/values delivered to the app (e.g. type, related ids). */
  data?: Record<string, string>;
}

/** Sends a push to every registered device of `userId` and prunes dead tokens. */
export async function sendPushToUser(
  admin: SupabaseClient,
  userId: string,
  content: PushContent,
): Promise<{ sent: number; failed: number; pruned: number }> {
  const app = getFirebaseApp();
  if (!app) return { sent: 0, failed: 0, pruned: 0 };

  const { data: rows, error } = await admin
    .from("device_tokens")
    .select("fcm_token")
    .eq("user_id", userId);
  if (error) throw error;

  const tokens = (rows ?? []).map((r) => r.fcm_token as string).filter(Boolean);
  if (tokens.length === 0) return { sent: 0, failed: 0, pruned: 0 };

  const appUrl = Deno.env.get("APP_URL");
  const result = await getMessaging(app).sendEachForMulticast({
    tokens,
    notification: { title: content.title, body: content.body },
    data: { ...(content.data ?? {}), title: content.title, body: content.body },
    android: { priority: "high", notification: { sound: "default" } },
    apns: { payload: { aps: { sound: "default" } } },
    webpush: {
      headers: { Urgency: "high" },
      notification: { icon: "/icons/Icon-192.png" },
      ...(appUrl?.startsWith("https://") ? { fcmOptions: { link: appUrl } } : {}),
    },
  });

  const dead = result.responses.flatMap((r, i) =>
    !r.success && DEAD_TOKEN_CODES.has(r.error?.code ?? "") ? [tokens[i]] : []
  );
  if (dead.length > 0) {
    await admin.from("device_tokens").delete().in("fcm_token", dead);
  }

  return { sent: result.successCount, failed: result.failureCount, pruned: dead.length };
}
