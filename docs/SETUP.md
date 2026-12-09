# LawLink — Environment Setup

This guide sets up LawLink from scratch on fresh Supabase, Firebase, GitHub and Netlify accounts.

> **Golden rule:** client-side values (Supabase URL, publishable key, Firebase web config, VAPID key) are *public* by design.
> Server-side values (Supabase **service-role / secret** key, Firebase **service-account JSON**, Resend API key, Android keystore) are **secrets**. Keep them out of git and the app bundle. They belong only in Supabase function secrets, CI secrets, or your password manager.

---

## 1. Prerequisites

| Tool | Install |
|---|---|
| Flutter (stable) | https://docs.flutter.dev/get-started/install |
| Supabase CLI | `npm i -g supabase` or `brew install supabase/tap/supabase` |
| FlutterFire CLI | `dart pub global activate flutterfire_cli` |
| Firebase CLI (used by FlutterFire) | `npm i -g firebase-tools` then `firebase login` |

---

## 2. Choose your app identifiers (do this first)

Pick the identifiers **before** creating Firebase apps. They are hard to change later and stores reject `com.example.*`.

- Android `applicationId`, e.g. `com.yourname.lawlink` → set in `android/app/build.gradle.kts` (`defaultConfig.applicationId`)
- iOS bundle id, e.g. `com.yourname.lawlink` → set in Xcode (Runner target → Signing & Capabilities)

---

## 3. Supabase

1. Create a new project at https://supabase.com/dashboard. Choose the region closest to your users.
2. **Project Settings → API Keys.** Copy the **Project URL** and the **Publishable key** (or legacy `anon` key). Never copy the secret / service-role key into the app.
3. Link the CLI:
   ```bash
   supabase login
   supabase link --project-ref <your-project-ref>
   ```
4. **Database schema** is created in Phase 1 (`supabase/migrations/`), then applied with `supabase db push`.
5. **Auth settings** (Dashboard → Authentication):
   - Set **Site URL** to your Netlify URL, and add `http://localhost:3000` to the redirect URLs.
   - Set the password policy to a minimum length of 8 with letters and digits.
   - Turn on **Confirm email** (enable it together with the Phase 1 signup trigger).
6. **Edge Function secrets.** Copy `supabase/functions/.env.example` to `supabase/functions/.env`, fill it in, then run:
   ```bash
   supabase secrets set --env-file supabase/functions/.env
   supabase functions deploy notify
   ```
   `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` are injected automatically. Don't set them yourself.

---

## 4. Resend (email)

1. Create an account at https://resend.com and **verify a sending domain**. Without one, Resend only delivers to your own address. That is why the old code hard-coded a single inbox.
2. Create an API key with **Sending access** only, then set `RESEND_API_KEY` and `EMAIL_FROM` as function secrets (see step 3.6).

---

## 5. Firebase (push notifications)

1. Create a new Firebase project (Google Analytics is optional).
2. Register the apps and regenerate the config files (this overwrites `lib/firebase_options.dart`, `android/app/google-services.json` and `firebase.json`):
   ```bash
   flutterfire configure --project=<firebase-project-id> --platforms=android,ios,web
   ```
3. **Web push:** Project settings → Cloud Messaging → *Web configuration*. Generate a key pair and use the public key as `FCM_VAPID_KEY`.
4. Copy the web app config into `web/firebase-messaging-sw.js` (replace the `REPLACE_WITH_*` placeholders).
5. **iOS push:**
   - Create an APNs Authentication Key (`.p8`) in the Apple Developer portal and upload it under Firebase → Cloud Messaging → Apple app configuration.
   - In Xcode, add the **Push Notifications** and **Background Modes → Remote notifications** capabilities.
6. **Server credentials:**
   1. Project settings → Service accounts → *Generate new private key*.
   2. Paste the JSON on one line into `FIREBASE_SERVICE_ACCOUNT` in `supabase/functions/.env`, run `supabase secrets set`, then **delete the downloaded file**.
7. **Restrict the API keys:** Google Cloud Console → APIs & Services → Credentials.
   - Browser key: HTTP referrers = your Netlify domain(s) + `localhost`.
   - Android key: package name + SHA-1.
   - iOS key: bundle id.

---

## 6. Run locally

```bash
cp env/dev.example.json env/dev.json   # fill in real values (gitignored)
flutter pub get
flutter run --dart-define-from-file=env/dev.json              # mobile
flutter run -d chrome --web-port 3000 --dart-define-from-file=env/dev.json   # web
```

---

## 7. Netlify (web hosting)

1. New site → *Import from Git* → choose the GitHub repo. The build settings come from `netlify.toml`.
2. Site settings → Environment variables: `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `FCM_VAPID_KEY`, and `FLUTTER_VERSION` (e.g. `3.38.3`). Use the same Flutter version as `ci.yml`, and include the *Deploy Previews* context (see [`docs/CI.md`](CI.md)).
3. After the first deploy, add the site URL to:
   - Supabase Auth → Site URL / redirect URLs
   - the `ALLOWED_ORIGINS` and `APP_URL` function secrets
   - the Firebase browser API key referrer restrictions

---

## 8. Android release signing

```bash
keytool -genkey -v -keystore ~/keys/lawlink-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then create `android/key.properties` (gitignored):

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=/absolute/path/to/lawlink-upload.jks
```

Back up the keystore and passwords in a password manager. If you lose them, you can't publish updates.

Add the keystore's SHA-1/SHA-256 fingerprints (`keytool -list -v -keystore …`) to the Android app in Firebase.

---

## 9. GitHub hygiene

- Enable **Secret scanning** and **Push protection** (Settings → Code security).
- Enable **Dependabot alerts**.
- Protect `main` with a ruleset that requires PRs and the four CI checks. See [`docs/CI.md`](CI.md) for the exact steps.

---

## 10. CI/CD

CI runs on every PR and push to `main`: format, analyze, tests and coverage, database migrations with pgTAP, edge-function checks, and a web build. Branch protection and Netlify deploy previews are set up as described in [`docs/CI.md`](CI.md).
