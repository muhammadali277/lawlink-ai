# LawLink

[![CI](https://github.com/muhammadali277/lawlink-ai/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/muhammadali277/lawlink-ai/actions/workflows/ci.yml)

LawLink connects people in Pakistan with **verified lawyers**: find a lawyer by city, court and specialty, book an appointment slot, chat, and keep meeting notes, on **web, Android and iOS** from one Flutter codebase.

## Features

- **Clients:** browse and search verified lawyers (server-side filters, infinite scroll), view profiles, book available slots, chat in real time, and get notifications.
- **Lawyers:** dashboard with today's agenda, slot management, approve or reject bookings, meeting notes with next-hearing dates, and chat.
- **Admins:** review and verify lawyer applications.
- **Notifications:** in-app list, web and mobile push (FCM) and email (Resend) through one secured Supabase Edge Function.

## Tech stack

| Layer | Technology |
|---|---|
| App | Flutter (web, Android, iOS), Riverpod 3, go_router, cached_network_image |
| Backend | Supabase: Postgres with Row-Level Security, RPCs, Realtime, Storage, Auth |
| Server code | Supabase Edge Functions (Deno, TypeScript) |
| Messaging | Firebase Cloud Messaging, Resend |
| Hosting | Netlify (web) |
| Quality | GitHub Actions: format, analyze, Flutter tests + coverage, pgTAP database tests, Deno checks, web build; Dependabot |

## Architecture

Feature-first, with `data → domain → presentation` per feature. Only repositories talk to Supabase; screens read Riverpod providers; errors surface as user-safe `AppException`s. Lists are paginated and updated through change-only realtime channels. All database access is protected by RLS and covered by pgTAP tests.

Read more: [Architecture](docs/ARCHITECTURE.md) · [Database](docs/DATABASE.md) · [CI/CD](docs/CI.md) · [Roadmap](docs/ROADMAP.md)

## Getting started

Full setup for new Supabase, Firebase and Netlify projects: [docs/SETUP.md](docs/SETUP.md).

```bash
cp env/dev.example.json env/dev.json        # fill in your project's public values (gitignored)
flutter pub get
flutter run -d chrome --web-port 3000 --dart-define-from-file=env/dev.json
```

## Checks (same as CI)

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-fatal-infos --fatal-warnings
flutter test --coverage
supabase start && supabase test db          # database: migrations + pgTAP
```

## Roadmap

Phases 0–3 (security, database as code, architecture, performance) are complete, and Phase 4 (CI/CD) is in progress. Next come deep-linkable routes, observability, an enterprise design system with responsive and accessible layouts, a v1.0 release, and then subscription plans for lawyers and firms. See [docs/ROADMAP.md](docs/ROADMAP.md).
