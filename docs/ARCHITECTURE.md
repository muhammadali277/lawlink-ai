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
| `/notifications`, `/profile/edit` | Notifications, edit profile | any signed-in user |
| `/lawyers/:id` | Lawyer profile | client, admin |
| `/lawyers/:id/book` | Booking (nested under the profile) | client |
| `/chats/:conversationId` | Chat thread | client, lawyer |
| `/appointments/:id/notes` | Meeting notes: editor for the appointment's lawyer, read-only for its client | client, lawyer |
| `/admin/lawyers/:id` | Review one lawyer application | admin |

**Detail pages are id-based.** Each takes only an id from the URL and loads its own data through a provider, so browser refresh, back/forward and shared links work on web. Build URLs with `AppRoutes.lawyerProfile(id)`, `AppRoutes.chat(id)` and so on; never push screens with `Navigator.push`/`MaterialPageRoute`.

- **Bad or unknown ids.** The router checks the id is a UUID (`isUuid`) before building the page, so a malformed link shows "not found" without a query. A well-formed id that doesn't exist, or that RLS hides from the caller, makes the repository return `null`, and the page shows a `NotFoundView` with a way home.
- **Instant first paint.** Lists may pass the row they already have as `extra` (e.g. the directory passes the `Lawyer`). The page renders it at once and still loads by id, which is the only path after a refresh.
- **Back from a deep link.** Detail pages use `AppBackButton`, which pops when there is history and otherwise goes to a sensible parent (e.g. the chats tab).
- **Starting a chat.** `openChatWith(context, ref, otherUserId:)` gets or creates the conversation, then navigates to `/chats/:conversationId`.
- **Role guard.** `AppRoutes.isAllowed` decides which roles can reach each path; RLS still decides what data they see.

## Data layer

| Feature | Repository (`data/`) | Providers (`presentation/providers/`) | Models (`domain/`) |
|---|---|---|---|
| auth | `AuthRepository` | `authStateChangesProvider`, `currentUserIdProvider`, `currentProfileProvider`, `signupFormProvider` (signup form) | `SignUpRequest`, `SignupValidators` |
| profile | `ProfileRepository` (profile, avatar upload) | — | `UserProfile`, `UserRole` |
| appointments | `AppointmentRepository` (book/approve/cancel via RPC), `SlotRepository` | `clientAppointmentsProvider`, `lawyerAppointmentsProvider`, `mySlotsProvider`, `appointmentByIdProvider(id)`, `bookingProvider(lawyerId)` (booking form) | `Appointment`, `LawyerSlot`, `MeetingType` |
| chat | `ChatRepository` | `conversationSummariesProvider` (one query via the `conversation_summaries` view), `conversationSummaryProvider(id)`, `unreadMessageCountProvider` (derived), `conversationMessagesProvider(id)` (paginated) | `ConversationSummary`, `ChatMessage` |
| lawyers | `LawyerRepository` (directory, profile, courts) | `lawyerFiltersProvider`, `lawyerDirectoryProvider` (paginated), `lawyerProfileProvider(id)`, `lawyerCourtsProvider(id)`, `currentLawyerProvider`, `courtsProvider` | `Lawyer`, `Court`, `CourtCatalog` |
| notifications | `NotificationRepository`, `NotifyService`, `PushNotificationService` | `notificationsProvider` (paginated), `unreadNotificationCountProvider` (server count) | `AppNotification` |
| meeting_notes | `MeetingNotesRepository` | — | `MeetingNote` |
| admin | `AdminRepository` | `adminLawyersProvider`, `adminLawyerProvider(id)`, `lawyerReviewProvider(id)` (verify/reject) | uses `Lawyer` |

Screens render providers with `AsyncValueView`, which gives consistent loading, error and retry states. They call repositories only from event handlers (taps, submits), never in `initState` or `build`.

## Performance, pagination and caching (Phase 3)

**Pagination.** Lists load in pages and hold a `Paginated<T>` (`lib/core/pagination/paginated.dart`): `items`, `hasMore`, `isLoadingMore`, `loadMoreError`. Notifiers expose `loadMore()` / `loadOlder()` and `refresh()`. A second `loadMore` while one is running is ignored.

| List | Strategy | Page size | UI |
|---|---|---|---|
| Notifications | keyset on `created_at` (`.lt(created_at)`) | 20 | pull to refresh + infinite scroll |
| Chat messages | keyset on `created_at`, newest page first | 30 | "Load earlier messages" header, scroll position kept |
| Lawyer directory | offset (`.range`), ordered by `name, id`; filters and search run on the server | 20 | pull to refresh + infinite scroll, 350 ms search debounce |

**Realtime.** Paginated lists no longer use `.stream()`, which re-downloads the whole result set on every change. `watchRowChanges` (`lib/core/supabase/realtime_changes.dart`) opens a change-only channel; notifiers merge inserts, updates and deletes into the loaded pages with `mergeById`, so duplicates from the overlap between fetch and subscription are dropped. The channel is removed when the provider is disposed. The chat list listens to `conversations` and to incoming `messages` on one channel and refetches the summary view, debounced by 150 ms.

**Counts.** The notification badge comes from a `count(exact)` head query, refreshed when the loaded notifications change, so it stays correct beyond the first page. The chat badge is summed from the chat list's `unread_count` — no extra subscription.

**Derived providers.** Values that screens used to compute in `build()` are providers: `lawyerAppointmentCountsProvider`, `todayApprovedAppointmentsProvider`, `unreadMessageCountProvider`. Widgets that need one field use `select` (e.g. the drawer) so they rebuild only when that field changes.

**Images.** All avatars go through `AppAvatar`, and other network images through `AppNetworkImage` (`lib/shared/widgets/app_avatar.dart`). Both use `cached_network_image` (disk cache on mobile, browser cache on web), decode at display size (`memCacheWidth/Height`), and show initials or a fallback while loading and on error. A missing or blank URL makes no request.

**Rules added.**
- No `addPostFrameCallback` or provider writes in `build()`; one-time reactions use `ref.listenManual` in `initState`.
- `DateFormat` instances are `static final`, not created per row.
- Search input is debounced before it reaches a provider.

## Conventions for upcoming phases

These rules apply to new code now, so later phases plug in without rewrites.

**UI and theme (prepares Phase 7)**
- New widgets take colours, text styles, spacing and radii from `Theme.of(context)` (and, from Phase 7, the `AppColors`/`AppSpacing` theme extensions), not from hard-coded `Colors.*` or literal numbers.
- Reusable UI goes in `lib/shared/`; feature widgets stay in their feature. Phase 7 moves shared components into `lib/shared/ui/`.
- Text that comes from users or data (names, court names, notes) is always bounded (`maxLines` + ellipsis, or wraps) and sits in `Flexible`/`Expanded` inside rows.
- Interactive icons get a `tooltip` or `Semantics` label.

**SaaS readiness (prepares Phases 9–10)**
- **Server is the authority.** Any limit that will become a paid feature (slots per week, featured listing, seats, exports) is enforced in an RPC or RLS policy, never only in the UI. The UI only shows the result.
- **One entitlements entry point.** Future feature checks go through a single `entitlementsProvider` / `Entitlements` value object (`allows(Feature.x)`, `limit(Limit.y)`). Feature code never compares plan names or prices.
- **Don't assume "lawyer = paying account".** Repositories take explicit ids (`lawyerId`, later `organizationId`) instead of reading the signed-in user deep inside data code, so firm accounts (many lawyers, one subscription) fit in later.
- **Verification ≠ subscription.** `verification_status` (bar and identity check) stays separate from billing status. A verified lawyer can be on any plan.
- **Billing is its own feature.** It lives in `features/billing/{data,domain,presentation}` plus `supabase/functions/billing-*`. Payment providers sit behind a `PaymentGateway` adapter. Webhooks (signature-verified, idempotent) are the only writers of subscription status.
- **Money and time.** Amounts are integer minor units plus an ISO currency (`PKR`, `USD`), never `double`. Periods and expiry are `timestamptz` in UTC; the UI shows Pakistan time.

## Forms and screen size (Phase 5)

- **Form state lives in notifiers.** Widgets keep only text controllers and focus; choices, validation and submission live in a notifier that tests can drive without a UI: `SignupFormNotifier` (+ `SignupValidators`), `BookingNotifier`, `LawyerReviewNotifier`. Field validators are plain static functions, used both by `TextFormField.validator` and again on submit.
- **Screens compose, widgets render.** A screen file wires providers and navigation; visual pieces live in the feature's `presentation/widgets/`. Aim for files under ~400 lines.

## Quality gates

CI ([`docs/CI.md`](CI.md)) blocks merges to `main` unless formatting, analysis (no warnings), Flutter tests, pgTAP database tests, edge-function checks and the web build all pass.

## Migration status

| Area | State |
|---|---|
| Folder structure, package imports | ✅ |
| Riverpod + go_router + guards | ✅ |
| Repositories + typed models for every feature | ✅ |
| No `Supabase.instance` / `.from()` in `presentation/` or `shared/` | ✅ |
| Chat list in one query (`conversation_summaries`), no polling | ✅ |
| Logger, AppException, `withOpacity` → `withValues` | ✅ |
| Pagination (notifications, chat, lawyers), change-only realtime | ✅ Phase 3 |
| Image caching (`AppAvatar`, `AppNetworkImage`) | ✅ Phase 3 |
| Derived providers, no work in `build()` | ✅ Phase 3 |
| CI quality gates (format, analyze, tests, pgTAP, edge functions, web build) | ✅ Phase 4 |
| Id-based routes for detail pages, deep links, not-found states | ✅ Phase 5 |
| Large screens split into widgets; form state and validation in notifiers | ✅ Phase 5 |
| Router, screen and form tests | ✅ Phase 5 |
| Design tokens, shared UI components, responsive layouts, a11y | ⏳ Phase 7 |
| Organizations, entitlements, billing | ⏳ Phases 9–10 |
