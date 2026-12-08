-- =============================================================================
-- LawLink · 03 · Row-Level Security and privileges
--
-- Model:
--   * Every table has RLS enabled; anything not explicitly allowed is denied.
--   * `anon` (not signed in) can only read the court list (needed on signup).
--   * Writes that need cross-row rules (booking, status changes, device
--     tokens) go through SECURITY DEFINER RPCs in migration 04 instead of
--     direct table writes.
--   * `(select auth.uid())` is used so Postgres evaluates it once per query.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Baseline privileges: start from nothing for anon, re-grant narrowly.
-- -----------------------------------------------------------------------------
revoke all on all tables in schema public from anon;
revoke all on all functions in schema public from anon, public;
alter default privileges in schema public revoke all on tables from anon;
alter default privileges in schema public revoke execute on functions from anon, public;

grant select on public.pakistan_courts to anon;
grant execute on function public.is_admin(), public.can_view_user(uuid) to authenticated;

alter table public.profiles        enable row level security;
alter table public.pakistan_courts enable row level security;
alter table public.lawyers         enable row level security;
alter table public.lawyer_courts   enable row level security;
alter table public.lawyer_slots    enable row level security;
alter table public.appointments    enable row level security;
alter table public.conversations   enable row level security;
alter table public.messages        enable row level security;
alter table public.notifications   enable row level security;
alter table public.device_tokens   enable row level security;
alter table public.meeting_notes   enable row level security;

-- -----------------------------------------------------------------------------
-- profiles
-- -----------------------------------------------------------------------------
create policy "profiles: read self, admins, verified lawyers and counterparts"
  on public.profiles for select to authenticated
  using (public.can_view_user(id));

create policy "profiles: update own"
  on public.profiles for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

create policy "profiles: admin update"
  on public.profiles for update to authenticated
  using (public.is_admin())
  with check (public.is_admin());
-- No INSERT/DELETE: rows are created by the signup trigger and removed by
-- deleting the auth user (cascade).

-- -----------------------------------------------------------------------------
-- pakistan_courts (reference data)
-- -----------------------------------------------------------------------------
create policy "courts: anyone can read active courts"
  on public.pakistan_courts for select to anon, authenticated
  using (is_active);

create policy "courts: admins can read inactive courts too"
  on public.pakistan_courts for select to authenticated
  using (public.is_admin());

create policy "courts: admin insert"
  on public.pakistan_courts for insert to authenticated
  with check (public.is_admin());

create policy "courts: admin update"
  on public.pakistan_courts for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "courts: admin delete"
  on public.pakistan_courts for delete to authenticated
  using (public.is_admin());

-- -----------------------------------------------------------------------------
-- lawyers
-- -----------------------------------------------------------------------------
create policy "lawyers: read verified, self, admins and counterparts"
  on public.lawyers for select to authenticated
  using (public.can_view_user(id));

create policy "lawyers: update own professional details"
  on public.lawyers for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));
-- (verification columns are additionally locked by lawyers_protect_columns)

create policy "lawyers: admin update (verification)"
  on public.lawyers for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- -----------------------------------------------------------------------------
-- lawyer_courts
-- -----------------------------------------------------------------------------
create policy "lawyer_courts: signed-in users can read"
  on public.lawyer_courts for select to authenticated
  using (true);

create policy "lawyer_courts: lawyer adds own"
  on public.lawyer_courts for insert to authenticated
  with check (lawyer_id = (select auth.uid()));

create policy "lawyer_courts: lawyer removes own"
  on public.lawyer_courts for delete to authenticated
  using (lawyer_id = (select auth.uid()));

-- -----------------------------------------------------------------------------
-- lawyer_slots
-- -----------------------------------------------------------------------------
create policy "slots: owner, admins, and anyone for verified lawyers"
  on public.lawyer_slots for select to authenticated
  using (
    lawyer_id = (select auth.uid())
    or public.is_admin()
    or exists (select 1 from public.lawyers l
               where l.id = lawyer_slots.lawyer_id and l.verification_status = 'verified')
  );

create policy "slots: lawyer creates own future, unbooked slots"
  on public.lawyer_slots for insert to authenticated
  with check (
    lawyer_id = (select auth.uid())
    and not is_booked
    and slot_date >= (now() at time zone 'Asia/Karachi')::date
  );

create policy "slots: lawyer deletes own unbooked slots"
  on public.lawyer_slots for delete to authenticated
  using (lawyer_id = (select auth.uid()) and not is_booked);
-- No UPDATE: is_booked is managed by the booking RPCs only.

-- -----------------------------------------------------------------------------
-- appointments (read-only for users; writes via RPC)
-- -----------------------------------------------------------------------------
create policy "appointments: participants and admins can read"
  on public.appointments for select to authenticated
  using (
    client_id = (select auth.uid())
    or lawyer_id = (select auth.uid())
    or public.is_admin()
  );

-- -----------------------------------------------------------------------------
-- conversations
-- -----------------------------------------------------------------------------
create policy "conversations: participants can read"
  on public.conversations for select to authenticated
  using (client_id = (select auth.uid()) or lawyer_id = (select auth.uid()));

-- A client may open a chat with any verified lawyer; a lawyer may open a chat
-- only with a client who has booked them.
create policy "conversations: start a permitted chat"
  on public.conversations for insert to authenticated
  with check (
    (
      client_id = (select auth.uid())
      and exists (select 1 from public.profiles p
                  where p.id = (select auth.uid()) and p.role = 'client')
      and exists (select 1 from public.lawyers l
                  where l.id = lawyer_id and l.verification_status = 'verified')
    )
    or (
      lawyer_id = (select auth.uid())
      and exists (select 1 from public.appointments a
                  where a.lawyer_id = (select auth.uid()) and a.client_id = conversations.client_id)
    )
  );
-- No UPDATE: last_message* is maintained by the messages trigger.

-- -----------------------------------------------------------------------------
-- messages
-- -----------------------------------------------------------------------------
create policy "messages: participants can read"
  on public.messages for select to authenticated
  using (
    exists (select 1 from public.conversations c
            where c.id = messages.conversation_id
              and (select auth.uid()) in (c.client_id, c.lawyer_id))
  );

create policy "messages: send as yourself to the other participant"
  on public.messages for insert to authenticated
  with check (
    sender_id = (select auth.uid())
    and not is_seen
    and exists (select 1 from public.conversations c
                where c.id = messages.conversation_id
                  and ((c.client_id = sender_id and c.lawyer_id = receiver_id)
                    or (c.lawyer_id = sender_id and c.client_id = receiver_id)))
  );

create policy "messages: receiver marks as seen"
  on public.messages for update to authenticated
  using (receiver_id = (select auth.uid()))
  with check (receiver_id = (select auth.uid()));

-- Only the is_seen column may be updated.
revoke update on public.messages from authenticated;
grant update (is_seen) on public.messages to authenticated;

-- -----------------------------------------------------------------------------
-- notifications (inserted only by the service role in the notify function)
-- -----------------------------------------------------------------------------
create policy "notifications: read own"
  on public.notifications for select to authenticated
  using (user_id = (select auth.uid()));

create policy "notifications: mark own as read"
  on public.notifications for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "notifications: delete own"
  on public.notifications for delete to authenticated
  using (user_id = (select auth.uid()));

revoke insert, update on public.notifications from authenticated;
grant update (is_read) on public.notifications to authenticated;

-- -----------------------------------------------------------------------------
-- device_tokens (registration goes through register_device_token RPC)
-- -----------------------------------------------------------------------------
create policy "device_tokens: read own"
  on public.device_tokens for select to authenticated
  using (user_id = (select auth.uid()));

create policy "device_tokens: delete own"
  on public.device_tokens for delete to authenticated
  using (user_id = (select auth.uid()));

revoke insert, update on public.device_tokens from authenticated;

-- -----------------------------------------------------------------------------
-- meeting_notes — lawyer only. Clients read the shared (non-private) fields
-- through get_shared_meeting_note().
-- -----------------------------------------------------------------------------
create policy "meeting_notes: lawyer reads own"
  on public.meeting_notes for select to authenticated
  using (lawyer_id = (select auth.uid()));

create policy "meeting_notes: lawyer writes notes for own appointments"
  on public.meeting_notes for insert to authenticated
  with check (
    lawyer_id = (select auth.uid())
    and exists (select 1 from public.appointments a
                where a.id = appointment_id
                  and a.lawyer_id = (select auth.uid())
                  and a.client_id = meeting_notes.client_id)
  );

create policy "meeting_notes: lawyer updates own"
  on public.meeting_notes for update to authenticated
  using (lawyer_id = (select auth.uid()))
  with check (
    lawyer_id = (select auth.uid())
    and exists (select 1 from public.appointments a
                where a.id = appointment_id
                  and a.lawyer_id = (select auth.uid())
                  and a.client_id = meeting_notes.client_id)
  );

create policy "meeting_notes: lawyer deletes own"
  on public.meeting_notes for delete to authenticated
  using (lawyer_id = (select auth.uid()));
