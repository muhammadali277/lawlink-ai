# LawLink — App Architecture

LawLink is a Flutter app (web, Android and iOS) on a Supabase backend. It is organised **feature-first**, and each feature is split into layers.

```
lib/
├── main.dart                 # bootstrap: error hooks, config check, Firebase, Supabase, ProviderScope
├── app/
│   ├── app.dart              # MaterialApp.router
│   ├── router.dart           # go_router + auth/role guard (routerProvider)
│   ├── routes.dart           # every URL + role rules (AppRoutes, ClientTab, LawyerTab)
│   └── not_found_screen.dart
├── core/                     # app-wide, feature-agnostic
│   ├── config/               # Env (dart-define), Supabase init
│   ├── errors/               # AppException hierarchy (user-safe messages)
│   ├── logging/              # AppLogger (debug-only output, reporter hook)
│   ├── navigation/           # global navigator / scaffold-messenger keys
│   ├── supabase/             # supabaseClientProvider
│   └── theme/
├── features/
│   └── <feature>/
│       ├── data/             # repositories/services: the ONLY code that talks to Supabase
│       ├── domain/           # typed models, enums, value objects (pure Dart)
│       └── presentation/     # screens, widgets, Riverpod providers
│   (admin, appointments, auth, chat, dashboard, lawyers, meeting_notes,
│    notifications, profile, shell)
└── shared/widgets/           # UI used by several features (drawer, scaffolds, empty states)
```

## Rules

1. **Dependencies flow inward.** `presentation → data → domain`. `domain` imports nothing from Flutter or Supabase.
2. **Widgets never call Supabase.** They read providers (`ref.watch`) and call repositories (`ref.read(xRepositoryProvider)`).
3. **Errors:** repositories catch everything and rethrow `AppException.from(e, st)`. The UI shows `e.message`, which is always safe for users.
4. **Logging:** use `const _log = AppLogger('Tag')` and never `print`. Output appears only in debug builds; in release, warnings and errors go to `AppLogger.reporter` (the crash-reporting hook).
5. **Navigation:** go through `context.go/push(AppRoutes.x)`. The router guard decides access:
   - Signed out: only `/login` and `/signup`.
   - Profile loading: the splash screen.
   - Profile missing: `/account-problem`.
   - Wrong role for the page: redirected to that role's home.
6. **Imports:** always `package:lawlink/...`, never relative paths.
7. **Platform safety:** no `dart:html` or `dart:io` in shared code. Use `kIsWeb` / `defaultTargetPlatform`.

## Routes

| URL | Screen | Who |
|---|---|---|
| `/login`, `/signup` | Auth | signed out |
| `/client/{home,appointments,chats,profile}` | Client shell (tab in URL) | client |
| `/lawyer/{dashboard,appointments,chats,profile}` | Lawyer shell | lawyer |
| `/lawyer/manage-slots` | Manage slots | lawyer |
| `/admin`, `/admin/verify-lawyers` | Admin | admin |
| `/notifications` | Notifications | any signed-in user |

Detail screens that take objects (lawyer profile, chat thread, meeting notes) are still pushed imperatively. They get their own URLs, such as `/lawyers/:id`, once their data comes from repositories.

## Data layer

| Feature | Repository (`data/`) | Providers (`presentation/providers/`) | Models (`domain/`) |
|---|---|---|---|
| auth | `AuthRepository` | `authStateChangesProvider`, `currentUserIdProvider`, `currentProfileProvider` | `SignUpRequest` |
| profile | `ProfileRepository` (profile, avatar upload) | — | `UserProfile`, `UserRole` |
| appointments | `AppointmentRepository` (book/approve/cancel via RPC), `SlotRepository` | `clientAppointmentsProvider`, `lawyerAppointmentsProvider`, `mySlotsProvider` | `Appointment`, `LawyerSlot` |
| chat | `ChatRepository` | `conversationSummariesProvider` (one query via the `conversation_summaries` view), `unreadMessageCountProvider`, `conversationMessagesProvider(id)` | `ConversationSummary`, `ChatMessage` |
| lawyers | `LawyerRepository` (directory, profile, courts) | `verifiedLawyersProvider`, `currentLawyerProvider`, `courtsProvider` | `Lawyer`, `Court` |
| notifications | `NotificationRepository`, `NotifyService`, `PushNotificationService` | `notificationsProvider`, `unreadNotificationCountProvider` | `AppNotification` |
| meeting_notes | `MeetingNotesRepository` | — | `MeetingNote` |
| admin | `AdminRepository` | `adminLawyersProvider` | uses `Lawyer` |

Screens render providers with `AsyncValueView`, which gives consistent loading, error and retry states. They call repositories only from event handlers (taps, submits), never in `initState` or `build`.

## Migration status (Phase 2)

| Area | State |
|---|---|
| Folder structure, package imports | ✅ |
| Riverpod + go_router + guards | ✅ |
| Repositories + typed models for every feature | ✅ |
| No `Supabase.instance` / `.from()` in `presentation/` or `shared/` | ✅ |
| Chat list in one query (`conversation_summaries`), no polling | ✅ |
| Logger, AppException, `withOpacity` → `withValues` | ✅ |
| URL routes for detail screens (`/lawyers/:id`, `/chats/:id`, …) | ⏳ Phase 4 |
