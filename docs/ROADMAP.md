# LawLink — Roadmap

LawLink connects clients with verified lawyers in Pakistan: discovery, appointment booking, chat, meeting notes and notifications. It runs on web, Android and iOS with Flutter and a Supabase backend.

The goal has three stages:

1. **Production-grade app:** secure, tested, fast and maintainable (Phases 0–6).
2. **Enterprise-grade product and v1.0 release:** polished design and a public demo (Phases 7–8).
3. **Subscription SaaS:** lawyers and firms pay monthly or yearly plans; clients stay free (Phases 9–11).

Each phase ships as one or more commits that keep `flutter analyze` at 0 errors and 0 warnings and keep all tests passing. From Phase 4 on, CI enforces this on every pull request.

| Phase | Theme | Status |
|---|---|---|
| 0 | Security hardening | ✅ Done |
| 1 | Database as code: schema, RLS, RPCs, pgTAP | ✅ Done |
| 2 | Architecture: feature-first, Riverpod, go_router, repositories, typed models | ✅ Done |
| 3 | Performance: pagination, change-only realtime, image caching, derived providers | ✅ Done |
| 4 | CI/CD and quality gates | ✅ Done |
| 5 | Navigation and screen decomposition | 🚧 In review (`feat/phase-5-routes`) |
| 6 | Reliability and observability | Planned |
| 7 | Enterprise design system, Pakistan legal UX, accessibility, responsiveness | Planned |
| 8 | v1.0 release and portfolio packaging | Planned |
| 9 | SaaS foundations: firms, plans, entitlements | Planned |
| 10 | Subscriptions and billing | Planned |
| 11 | SaaS operations and growth | Planned |

---

## ✅ Phases 0–3 (done)

- **0. Security:** removed hard-coded keys, injected config with `--dart-define`, secret hygiene, a single locked-down `notify` edge function with JWT checks, a CORS allow-list and HTML escaping.
- **1. Database:** migrations in `supabase/migrations/`, RLS on every table, RPCs for state changes (booking, approval, cancellation), triggers, a `conversation_summaries` view, and 48 pgTAP tests.
- **2. Architecture:** `data / domain / presentation` per feature, Riverpod 3, go_router with auth and role guards, `AppLogger`, `AppException`, repositories for all Supabase access, and typed models.
- **3. Performance:** keyset and offset pagination, change-only realtime channels, server-side unread counts, `cached_network_image` avatars decoded at display size, and derived providers instead of computing in `build()`.

## ✅ Phase 4 — CI/CD and quality gates

**Goal:** no change reaches `main` without automated checks.

- GitHub Actions (`.github/workflows/ci.yml`) runs on every push to `main` and every pull request:
  - **flutter:** `pub get --enforce-lockfile`, `dart format` check, `flutter analyze --fatal-warnings`, `flutter test --coverage`, coverage summary and artifact, optional Codecov upload.
  - **database:** local Supabase stack, all migrations applied, `supabase test db` (pgTAP), `supabase db lint`.
  - **edge-functions:** `deno check`, `deno lint` and `deno test` for `supabase/functions`.
  - **web-build:** a release build through `scripts/netlify_build.sh` (the same script Netlify runs) with placeholder config. No secrets in CI.
- Dependabot for pub packages and GitHub Actions; a PR template with the architecture checklist; a CI badge in the README.
- Branch protection (ruleset) on `main` with the four required checks, plus Netlify deploy previews per PR. Steps are in [`docs/CI.md`](CI.md).
- Edge function CORS accepts Netlify deploy-preview origins through a safe `*` pattern.

## 🚧 Phase 5 — Navigation and screen decomposition

**Goal:** every screen has a URL, and no screen file is a monolith.

**Delivered (in review on `feat/phase-5-routes`):**

- Every detail page has an id-based route and loads its own data. Malformed ids are rejected by the router (`isUuid`); unknown or hidden ids show a not-found page.
- `/profile/edit` was added, and `/notifications` is now pushed by URL instead of `MaterialPageRoute`.
- Booking moved out of the lawyer profile into its own page, `/lawyers/:id/book`.
- The four monolith screens now range from 107 to 257 lines; their parts live in `presentation/widgets/`.
- Form state and validation moved into `SignupFormNotifier`, `BookingNotifier` and `LawyerReviewNotifier`, with unit tests.
- New tests: router deep links, unknown ids and role guards; dashboard, signup and booking widget tests; not-found view.

**Original plan:**

- Replace the remaining `Navigator.push` / `MaterialPageRoute` calls (7 files) with go_router routes that take ids and load their own data:
  - `/lawyers/:id`, `/lawyers/:id/book`
  - `/chats/:conversationId`
  - `/appointments/:id/notes`
  - `/admin/lawyers/:id`
- Refresh, back/forward and shared links work on web. Unknown ids show a clean "not found" state.
- Split the four largest screens into focused widgets under `presentation/widgets/` (target under ~400 lines per file):
  - `lawyer_detail_screen` (2,181 lines)
  - `lawyer_dashboard` (1,285)
  - `chat_screen` (841)
  - `signup_screen` (815)
- Form state and validation move into notifiers with unit tests.
- Widget tests for the main screens; router tests for deep links and role guards.

## Phase 6 — Reliability and observability

**Goal:** we learn about production problems before users report them.

- Crash and error reporting (Sentry for Flutter on web and mobile) connected to `AppLogger.reporter`, with user id only (no personal data), release and environment tags, and source maps / debug symbols uploaded from CI.
- Structured logging and error reporting in the `notify` edge function.
- **Connectivity layer:** a `connectivityProvider` that combines interface state with a real reachability check, and one retry policy (backoff, capped) used by repositories for idempotent reads. Phase 7 designs the offline banner on top of it.
- Realtime resilience: resubscribe and refetch after reconnect or after the app returns from background.
- Push-token health: refresh on rotation, clean up on sign-out, and remove dead tokens on the server.
- A **staging** Supabase project for Netlify deploy previews and manual QA, so previews never touch production data.
- Integration tests (`integration_test/`) for the main flows: sign up → book → approve → chat. Run in CI on web or an emulator.

## Phase 7 — Enterprise design system, Pakistan legal UX, accessibility, responsiveness and smoothness

**Goal:** LawLink looks and feels like a trustworthy, enterprise-grade legal platform built for Pakistan: calm, authoritative and fast on every screen size.

### 7A. Design system and theme: deep emerald identity

The theme is restrained and dignified: deep emerald/forest green as the identity colour, balanced by deep slate/charcoal, with muted brass/gold only for small highlights such as the *Verified* badge. Surfaces are clean and highly legible, and dark mode uses the same tokens.

- **Tokens** in `lib/core/theme/` as a `ThemeExtension` (`AppColors`, `AppSpacing`, `AppRadii`, `AppTypography`, `AppElevation`), with light and dark sets. Widgets read tokens only; **no hard-coded `Colors.*` or magic numbers** in features.
- **Proposed starting palette** (contrast checked against WCAG 2.2; final values decided in 7A):

  | Role | Light | Dark | Notes |
  |---|---|---|---|
  | Primary (emerald) | `#0B5D3B` | `#5BC48F` | White on `#0B5D3B` = 7.95:1 (AAA); dark text `#0F1A14` on `#5BC48F` = 8.26:1 |
  | Primary container | `#E7F3EC` | `#123A28` | Emerald text on container = 6.97:1 |
  | Neutral / ink (slate) | `#1F2933` | `#E6ECE8` | Body text on `#F7F8F6` = 13.85:1 |
  | Surface / background | `#FFFFFF` / `#F7F8F6` | `#121A16` / `#0E1411` | |
  | Muted text | `#52606D` | `#A3B1A9` | 6.06:1 on background |
  | Accent (brass) | `#B08D57` fill with ink text (4.77:1); `#8A6A2F` for brass text (5.02:1) | `#D4B47A` | **Never white text on brass** (3.09:1 fails) |
  | Error / Warning / Info | `#B42318` / `#B54708` / `#175CD3` | lighter tints | Each ≥ 5.4:1 with white |

  Success is not shown as plain green, so it isn't confused with brand green. It uses a check icon plus a label.

- **Typography:** a high-legibility sans for UI, with a clear scale (display, headline, title, body, label) and tabular figures for dates, times and counts.
  - Font fallback covers **Urdu/Arabic script** (for example Noto Naskh Arabic, or Noto Nastaliq Urdu for display), so mixed English/Urdu names render correctly.
  - On web the fonts are subset to keep the download small.
- **Components** in `lib/shared/ui/`, used by every feature:
  - `AppButton` (primary, secondary, tertiary, destructive; loading state)
  - `AppCard`, `SectionHeader`, `StatusChip` (pending, approved, rejected, cancelled, verified)
  - `AppTextField` (label, help, error, counter), `AppSearchField`
  - `AppAvatar`, `VerifiedBadge`, `EmptyState`, `ErrorState`, `LoadingSkeleton`, `ConfirmDialog`
  - One spacing scale (4/8/12/16/24/32) and one radius scale (8/12/16/pill).
- **Text safety:** court names, legal notes and long or mixed names never overflow or clip. Use `maxLines` with ellipsis plus a full-text tooltip or expansion, `Flexible`/`Expanded` in rows, and soft wrapping. Golden tests cover this at 200% text scale.

### 7B. Enterprise layout redesign and consistency

- Clear visual hierarchy on every screen: page title → primary action → structured sections and cards, with balanced density (no walls of text, no empty acres).
- **Pakistan legal UX:**
  - Court and city taxonomy from the seeded courts table; bar enrolment and verification shown with the brass *Verified* badge.
  - PKR fee display with `intl` formatting; dates and times in Pakistan Standard Time.
  - Hearing dates prominent in meeting notes.
  - Wording that is professional and plain.
- Redesign per feature on the shared components: `lawyers` (directory, profile), `appointments` (booking, lists, slot management), `chat`, `meeting notes`, `profile`, `admin` (verification queue).
- Standard **loading, empty and error** states everywhere (skeletons instead of spinners for lists).
- **Offline banner:** a slim, non-intrusive bar driven by Phase 6's `connectivityProvider`, with a *Retry* action. Cached content stays visible. Write actions are disabled with an explanation instead of failing silently.

### 7C. Responsive web and mobile

- Breakpoints: compact `< 600`, medium `600–1024`, expanded `> 1024`.
- **Mobile:** thumb-reachable primary actions, bottom navigation, and keyboard-safe forms (`Scaffold.resizeToAvoidBottomInset`, scroll-into-view, sensible `TextInputAction` order).
- **Tablet and desktop web:** `NavigationRail` / side navigation, a comfortable reading width (~720 px for text-heavy screens), and **two-pane layouts** where they help:
  - chats list + thread
  - lawyers directory + profile
  - appointments list + details
  - admin verification queue + application
- Two-pane layouts reuse the Phase 5 routes, so URLs stay correct in both layouts.

### 7D. Accessibility (WCAG 2.2 AA target)

- `Semantics` labels on icon buttons, avatars ("Profile photo of …"), badges ("Verified lawyer", "3 unread messages"), status chips and navigation items. Decorative images are excluded from semantics.
- Contrast ≥ 4.5:1 for text and ≥ 3:1 for UI components and focus rings, in both themes.
- Tap targets ≥ 48×48 dp.
- **Keyboard and focus on web:** logical tab order, visible focus rings, Enter/Space activation, Esc closes dialogs, and focus moves to the new page heading after navigation.
- Respects system text scale (to 200%) and reduce-motion.
- Checked with `meetsGuideline` tests (contrast, tap targets, labels) in CI, plus a manual screen-reader pass (TalkBack, VoiceOver, NVDA on web).

### 7E. Lag-free smoothness (mobile and web)

- **Budgets:** 60 fps on a mid-range Android and in Chrome, with no frame over 16 ms during list scroll, tab switches or navigation (checked in DevTools / `--profile`).
- `build()` stays free of heavy computation (derived providers, `select`, `const` widgets); lists use builders with stable keys.
- All network images are decoded at display size (`memCacheWidth/Height`, `cacheWidth/cacheHeight`) and cached.
- No expensive per-frame effects: no large live blurs or shadows on scrolling content; `RepaintBoundary` around heavy static parts.
- Transitions are short (150–250 ms) with standard curves, and turn into fades or nothing when reduce-motion is on.
- Web build size is tracked in CI (from Phase 4's build job). Fonts and icons are tree-shaken.

**Done when:**

- Golden tests pass for key screens in light and dark at 3 widths.
- Accessibility guideline tests pass.
- There are no overflow errors at 200% text scale.
- Performance budgets are met on the reference devices.

## Phase 8 — v1.0 release and portfolio packaging

- README with screenshots or a GIF, an architecture diagram, the stack, setup and test commands. ADRs (short decision records) for the key choices.
- Live Netlify demo with seeded demo accounts (client, lawyer, admin) on the staging project.
- Signed Android release (APK/AAB on GitHub Releases, Play internal testing) and an iOS TestFlight build. Release workflow triggered by tags (`v*`).
- CHANGELOG, semantic versioning, privacy policy and terms pages (needed before the stores and before billing).

## Phase 9 — SaaS foundations: firms, plans and entitlements

No payments yet; this phase makes the product ready to sell.

- **Organizations (firms):** an `organizations` table with `organization_members` (owner, admin, lawyer). A solo lawyer is a firm of one. RLS scopes firm data to members.
- **Plans and entitlements** stored in the database:
  - Tables: `plans`, `plan_entitlements`, `subscriptions` (status: `trialing`, `active`, `past_due`, `canceled`, `expired`; current period start/end in UTC; grace period).
  - Entitlements are named limits and features, such as `max_open_slots_per_week`, `featured_listing`, `team_seats`, `meeting_notes_export`.
- **Enforcement on the server:** RPCs and RLS check entitlements (for example `create_slot` refuses beyond the plan limit). The app only *reflects* limits, through one `entitlementsProvider` and an `Entitlements` value object. Feature code calls `entitlements.allows(Feature.x)` / `limit(Limit.y)` and never checks plan names.
- Free trial on signup for lawyers, and a "plan & usage" screen. Admin can grant or extend plans manually (for pilots and sales).

## Phase 10 — Subscriptions and billing

- `features/billing/` (data/domain/presentation) in the app, plus `supabase/functions/billing-*` edge functions.
- **Payment gateway abstraction** (`PaymentGateway` in the edge functions) so providers are adapters:
  - **Pakistan:** evaluate local options such as Safepay, PayFast, JazzCash and Easypaisa (cards, wallets, bank transfer).
  - **International:** a merchant of record such as Paddle or Lemon Squeezy, or Stripe through an eligible foreign entity.
  - Confirm each provider's current availability, recurring-billing support and fees for Pakistani businesses when this phase starts.
- **Webhooks are the source of truth:** verify signatures, use idempotency keys, and update `subscriptions` server-side. The app never marks itself as paid.
- Renewals, expiry, grace period and dunning (reminder emails and push through `notify`), plus upgrade and downgrade with proration rules.
- **Wallet flows:** many Pakistani wallet payments are one-off rather than auto-recurring, so the design supports both auto-renew (cards) and "pay for the next period" renewal with reminders.
- Invoices and receipts (PDF, email) in PKR or USD; tax fields (for example NTN/STRN) ready for FBR requirements.
- Money stored as integer minor units with an ISO currency code; never floating point.

## Phase 11 — SaaS operations and growth

- Admin console: customers, subscriptions, MRR/churn, refunds, manual adjustments, and an audit log.
- Product analytics (privacy-respecting), funnels (signup → verification → first booking), and feature flags.
- Firm features: shared calendar, case and client records, and roles and permissions within a firm.
- Data retention, export and deletion (account deletion is required by the stores), backups and restore drills, and incident runbooks.
- Scale: database indexes and query review from production metrics, rate limits on edge functions, and CDN and caching review.
