# LawLink — Database

The whole database (schema, security rules, business logic and reference data) lives in version-controlled SQL migrations in `supabase/migrations/`. Nothing is clicked together in the dashboard.

| Migration | Contents |
|---|---|
| `…120000_core_schema.sql` | 11 tables, constraints, indexes, `updated_at` triggers |
| `…120100_auth_helpers_and_triggers.sql` | `is_admin()`, `can_view_user()`, signup trigger, column-protection and sync triggers |
| `…120200_rls_policies.sql` | Row-Level Security on every table, plus column-level grants |
| `…120300_rpcs.sql` | `book_appointment`, `set_appointment_status`, `cancel_appointment`, `add_lawyer_courts`, `register_device_token`, `get_shared_meeting_note` |
| `…120400_views.sql` | `conversation_summaries` (one-query chat list, used from Phase 3) |
| `…120500_storage_and_realtime.sql` | `profile-images` bucket + policies, Realtime publication |
| `…120600_seed_pakistan_courts.sql` | Starter list of 44 Pakistani courts |

Tests: `supabase/tests/database/rls_and_rpcs.test.sql` contains 48 pgTAP assertions covering the security model.

---

## Security model

- **Deny by default.** RLS is enabled on every table, so anything not explicitly allowed is refused. Users who aren't signed in can only read the court list.
- **The server assigns roles.** Sign-up only sends user metadata; the `handle_new_user` trigger creates the profile, lawyer row and courts.
  - Users can only choose `client` or `lawyer`.
  - Admins are promoted manually (see below).
  - A trigger blocks users from changing `role` or `email` themselves.
- **Lawyer verification is admin-only.** Lawyers can't change any verification field. Changing their licence number automatically sets them back to `pending`.
- **Appointments are written only through RPCs.**
  - `book_appointment` locks the slot and validates everything.
  - A unique partial index (`appointments_one_active_per_slot`) makes double-booking impossible, even with simultaneous requests.
- **Privacy:**
  - Users only see profiles of verified lawyers, people they share an appointment or chat with, and themselves.
  - `private_notes` on meeting notes are never returned to clients.
  - Message text is immutable; only `is_seen` / `is_read` can be updated.
- **Notifications** are inserted only by the `notify` Edge Function (service role). Each one is de-duplicated per (recipient, type, record).
- **Storage:** users can only write to `profile-images/profiles/<their-uid>/…`. Files are limited to images of 2 MB or less.

---

## Applying migrations to your Supabase project

Run all commands from the repo root. The project must already be linked (`supabase link --project-ref <ref>`).

```bash
# 1. See what will be applied (Local column filled, Remote column empty)
supabase migration list

# 2. Preview without changing anything
supabase db push --dry-run

# 3. Apply
supabase db push

# 4. Confirm local and remote now match
supabase migration list

# 5. Run Supabase's security/performance linter against the live database
supabase db lint --linked --level warning
```

> If `db push` fails because a table already exists, you created something by hand during setup. This should be a fresh project, so drop that object in the SQL editor and push again.
>
> Delete any test users created **before** this push (Dashboard → Authentication → Users). They have no profile row, so they would see "account profile is incomplete".

### Verify in the dashboard (SQL Editor)

```sql
-- Every public table must show rowsecurity = true
select tablename, rowsecurity from pg_tables where schemaname = 'public' order by 1;

-- Expect 44
select count(*) from public.pakistan_courts;

-- Policies per table
select tablename, count(*) as policies
from pg_policies where schemaname in ('public', 'storage')
group by 1 order by 1;

-- Signup trigger exists
select tgname from pg_trigger where tgrelid = 'auth.users'::regclass and not tgisinternal;
```

Also check **Dashboard → Advisors → Security Advisor**. You should see no errors. A warning about `SECURITY DEFINER` functions being callable is expected for the RPCs, because each one checks `auth.uid()` itself.

### After pushing

1. **Turn on email confirmation:** Authentication → Sign In / Providers → Email → *Confirm email* = ON. The signup trigger makes this safe now.
2. **Create your admin:** sign up normally in the app, then run in the SQL Editor:
   ```sql
   update public.profiles set role = 'admin' where email = 'you@example.com';
   ```
   This runs as `postgres`, which the role-protection trigger allows.
3. **Smoke test the app:**
   - Sign up a client and a lawyer (who picks courts).
   - As admin, verify the lawyer.
   - As the lawyer, create slots.
   - As the client, book a slot, then try booking the same slot from another account.
   - As the lawyer, approve, then chat both ways.
   - Check the push notification and email arrive.

---

## Running the tests locally (optional, needs Docker)

```bash
supabase start          # local Supabase stack
supabase db reset       # applies all migrations to the local DB
supabase test db        # runs supabase/tests/**/*.test.sql with pgTAP
supabase stop
```

---

## Changing the schema later

Never edit an applied migration. Create a new one instead:

```bash
supabase migration new short_description   # creates supabase/migrations/<timestamp>_short_description.sql
# write SQL, add/adjust tests, then:
supabase db reset && supabase test db      # local
supabase db push                           # remote
```
