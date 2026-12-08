-- =============================================================================
-- LawLink · 05 · Read-optimised views
-- security_invoker = true → the caller's RLS applies, so these views never
-- expose more than the underlying tables do.
-- =============================================================================

-- One row per conversation the caller participates in, with both parties'
-- display data, the caller's unread count and the last message's seen state.
-- Replaces the 4-queries-per-conversation loop in ChatService (Phase 3).
create or replace view public.conversation_summaries
with (security_invoker = true)
as
select
  c.id,
  c.client_id,
  c.lawyer_id,
  c.last_message,
  c.last_sender_id,
  c.last_message_time,
  c.created_at,
  jsonb_build_object('name', cp.name, 'profile_image', cp.profile_image) as client,
  jsonb_build_object('name', lp.name, 'profile_image', lp.profile_image) as lawyer,
  (
    select count(*)::int
    from public.messages m
    where m.conversation_id = c.id
      and m.receiver_id = (select auth.uid())
      and not m.is_seen
  ) as unread_count,
  coalesce((
    select m.is_seen
    from public.messages m
    where m.conversation_id = c.id
    order by m.created_at desc
    limit 1
  ), false) as is_seen
from public.conversations c
left join public.profiles cp on cp.id = c.client_id
left join public.profiles lp on lp.id = c.lawyer_id;

revoke all on public.conversation_summaries from anon;
grant select on public.conversation_summaries to authenticated;
