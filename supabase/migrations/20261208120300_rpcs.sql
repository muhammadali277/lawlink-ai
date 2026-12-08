-- =============================================================================
-- LawLink · 04 · RPCs (business operations that must be atomic / authorised)
-- Called from Flutter with supabase.rpc('<name>', params: {...}).
-- =============================================================================

-- The app serves Pakistan; "today" for slot validity uses local time.
create or replace function private.today_pk()
returns date
language sql
stable
set search_path = ''
as $$
  select (now() at time zone 'Asia/Karachi')::date;
$$;

-- -----------------------------------------------------------------------------
-- book_appointment — atomic slot booking.
--   Locks the slot row, validates everything server-side, inserts the
--   appointment with server-derived names/images, and marks the slot booked.
--   The unique partial index appointments_one_active_per_slot is the final
--   guard against races.
-- -----------------------------------------------------------------------------
create or replace function public.book_appointment(
  p_slot_id       uuid,
  p_meeting_type  text default 'online',
  p_notes         text default ''
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid     uuid := auth.uid();
  v_client  public.profiles%rowtype;
  v_lawyer  public.lawyers%rowtype;
  v_slot    public.lawyer_slots%rowtype;
  v_id      uuid;
begin
  if v_uid is null then
    raise exception 'You must be signed in to book.' using errcode = '28000';
  end if;

  select * into v_client from public.profiles where id = v_uid;
  if v_client.role is distinct from 'client' then
    raise exception 'Only client accounts can book appointments.' using errcode = '42501';
  end if;

  if coalesce(p_meeting_type, '') not in ('online', 'office') then
    raise exception 'Invalid meeting type.' using errcode = '22023';
  end if;
  if char_length(coalesce(p_notes, '')) > 2000 then
    raise exception 'Notes must be 2000 characters or fewer.' using errcode = '22023';
  end if;

  select * into v_slot from public.lawyer_slots where id = p_slot_id for update;
  if not found then
    raise exception 'This slot no longer exists.' using errcode = 'P0002';
  end if;
  if v_slot.is_booked then
    raise exception 'This slot is already booked.' using errcode = 'P0001';
  end if;
  if v_slot.slot_date < private.today_pk() then
    raise exception 'This slot is in the past.' using errcode = 'P0001';
  end if;

  select * into v_lawyer from public.lawyers where id = v_slot.lawyer_id;
  if v_lawyer.verification_status is distinct from 'verified' then
    raise exception 'This lawyer is not accepting bookings.' using errcode = 'P0001';
  end if;

  begin
    insert into public.appointments (
      client_id, lawyer_id, slot_id, appointment_date, slot_time,
      meeting_type, notes, status,
      client_name, client_profile_image, lawyer_name, lawyer_image
    ) values (
      v_uid, v_lawyer.id, v_slot.id, v_slot.slot_date, v_slot.slot_time,
      p_meeting_type, btrim(coalesce(p_notes, '')), 'pending',
      v_client.name, v_client.profile_image, v_lawyer.name, v_lawyer.profile_image
    )
    returning id into v_id;
  exception when unique_violation then
    raise exception 'This slot is already booked.' using errcode = 'P0001';
  end;

  update public.lawyer_slots set is_booked = true where id = v_slot.id;
  return v_id;
end;
$$;

-- -----------------------------------------------------------------------------
-- set_appointment_status — lawyer decides on / completes an appointment.
--   pending  → approved | rejected
--   approved → completed | cancelled
-- -----------------------------------------------------------------------------
create or replace function public.set_appointment_status(
  p_appointment_id uuid,
  p_status         text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid  uuid := auth.uid();
  v_appt public.appointments%rowtype;
begin
  select * into v_appt from public.appointments where id = p_appointment_id for update;
  if not found or v_appt.lawyer_id is distinct from v_uid then
    raise exception 'Appointment not found.' using errcode = 'P0002';
  end if;

  if not (
       (v_appt.status = 'pending'  and p_status in ('approved', 'rejected'))
    or (v_appt.status = 'approved' and p_status in ('completed', 'cancelled'))
  ) then
    raise exception 'Cannot change an appointment from % to %.', v_appt.status, p_status
      using errcode = 'P0001';
  end if;

  update public.appointments set status = p_status where id = v_appt.id;

  if v_appt.slot_id is not null and p_status in ('rejected', 'cancelled') then
    update public.lawyer_slots set is_booked = false where id = v_appt.slot_id;
  end if;
end;
$$;

-- -----------------------------------------------------------------------------
-- cancel_appointment — client withdraws a pending/approved booking.
-- -----------------------------------------------------------------------------
create or replace function public.cancel_appointment(p_appointment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_appt public.appointments%rowtype;
begin
  select * into v_appt from public.appointments where id = p_appointment_id for update;
  if not found or v_appt.client_id is distinct from auth.uid() then
    raise exception 'Appointment not found.' using errcode = 'P0002';
  end if;
  if v_appt.status not in ('pending', 'approved') then
    raise exception 'Only pending or approved appointments can be cancelled.' using errcode = 'P0001';
  end if;

  update public.appointments set status = 'cancelled' where id = v_appt.id;
  if v_appt.slot_id is not null then
    update public.lawyer_slots set is_booked = false where id = v_appt.slot_id;
  end if;
end;
$$;

-- -----------------------------------------------------------------------------
-- add_lawyer_courts — bulk add practising courts (runs with caller's rights,
-- so RLS still applies).
-- -----------------------------------------------------------------------------
create or replace function public.add_lawyer_courts(p_lawyer_id uuid, p_court_ids uuid[])
returns void
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if p_lawyer_id is distinct from auth.uid() then
    raise exception 'You can only add courts to your own profile.' using errcode = '42501';
  end if;
  insert into public.lawyer_courts (lawyer_id, court_id)
  select p_lawyer_id, c.id
  from public.pakistan_courts c
  where c.id = any (p_court_ids) and c.is_active
  on conflict do nothing;
end;
$$;

-- -----------------------------------------------------------------------------
-- register_device_token — upsert this device's FCM token for the caller.
-- SECURITY DEFINER so a token previously owned by another account on the
-- same device is re-assigned instead of failing RLS.
-- -----------------------------------------------------------------------------
create or replace function public.register_device_token(p_token text, p_platform text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Not signed in.' using errcode = '28000';
  end if;
  if p_platform not in ('web', 'android', 'ios', 'other') then
    raise exception 'Invalid platform.' using errcode = '22023';
  end if;

  insert into public.device_tokens (user_id, fcm_token, platform)
  values (v_uid, p_token, p_platform)
  on conflict (fcm_token) do update
    set user_id = excluded.user_id,
        platform = excluded.platform,
        updated_at = now();

  -- Keep at most 10 devices per user (oldest dropped).
  delete from public.device_tokens
  where id in (
    select id from public.device_tokens
    where user_id = v_uid
    order by updated_at desc
    offset 10
  );
end;
$$;

-- -----------------------------------------------------------------------------
-- get_shared_meeting_note — what a client (or the lawyer) may see of the
-- notes for an appointment. Never returns private_notes.
-- -----------------------------------------------------------------------------
create or replace function public.get_shared_meeting_note(p_appointment_id uuid)
returns table (
  id                  uuid,
  appointment_id      uuid,
  lawyer_id           uuid,
  client_id           uuid,
  case_summary        text,
  meeting_discussion  text,
  documents_required  text,
  next_hearing        date,
  created_at          timestamptz,
  updated_at          timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select n.id, n.appointment_id, n.lawyer_id, n.client_id, n.case_summary,
         n.meeting_discussion, n.documents_required, n.next_hearing,
         n.created_at, n.updated_at
  from public.meeting_notes n
  where n.appointment_id = p_appointment_id
    and (select auth.uid()) in (n.client_id, n.lawyer_id);
$$;

-- -----------------------------------------------------------------------------
-- Execute privileges: signed-in users only.
-- -----------------------------------------------------------------------------
revoke all on function
  public.book_appointment(uuid, text, text),
  public.set_appointment_status(uuid, text),
  public.cancel_appointment(uuid),
  public.add_lawyer_courts(uuid, uuid[]),
  public.register_device_token(text, text),
  public.get_shared_meeting_note(uuid)
from public, anon;

grant execute on function
  public.book_appointment(uuid, text, text),
  public.set_appointment_status(uuid, text),
  public.cancel_appointment(uuid),
  public.add_lawyer_courts(uuid, uuid[]),
  public.register_device_token(text, text),
  public.get_shared_meeting_note(uuid)
to authenticated;
