## What & why

<!-- One or two sentences: what this PR changes and the reason. Link the issue / roadmap phase. -->

Roadmap phase: <!-- e.g. Phase 5 — Navigation & screen decomposition -->

## Type of change

- [ ] Feature
- [ ] Bug fix
- [ ] Refactor (no behaviour change)
- [ ] Database migration / RLS / RPC
- [ ] CI, tooling or docs

## Checklist

- [ ] `dart format lib test` — no changes
- [ ] `flutter analyze` — 0 errors, 0 warnings
- [ ] `flutter test` passes; new logic has tests
- [ ] Architecture rules kept (docs/ARCHITECTURE.md): no Supabase calls in `presentation/` or `shared/`, repositories return typed models, errors surface as `AppException`
- [ ] No secrets, keys or `env/*.json` (other than `*.example.json`) committed

**If the database changed**

- [ ] New migration file in `supabase/migrations/` (existing migrations are never edited)
- [ ] RLS covers the new tables/columns, and pgTAP tests were added or updated
- [ ] `supabase test db` passes locally

**If the UI changed**

- [ ] Screenshots or a short recording below (mobile and wide web where relevant)
- [ ] Loading, empty and error states handled; no text overflow

## Screenshots / notes for the reviewer

