-- =============================================================================
-- LawLink · 02 · Auth helpers, signup trigger and integrity triggers
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Role helpers (SECURITY DEFINER so they can be used inside RLS policies
-- without recursive policy evaluation). search_path is pinned to ''.
-- -----------------------------------------------------------------------------
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'admin'
  );
$$;
comment on function public.is_admin() is 'True when the calling user has role admin.';

-- True when the caller may see the profile/lawyer row of `target`:
-- themselves, admins, any verified lawyer, or someone they share an
-- appointment or conversation with.
create or replace function public.can_view_user(target uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    target = (select auth.uid())
    or public.is_admin()
    or exists (select 1 from public.lawyers l
               where l.id = target and l.verification_status = 'verified')
    or exists (select 1 from public.appointments a
               where (a.client_id = (select auth.uid()) and a.lawyer_id = target)
                  or (a.lawyer_id = (select auth.uid()) and a.client_id = target))
    or exists (select 1 from public.conversations c
               where (c.client_id = (select auth.uid()) and c.lawyer_id = target)
                  or (c.lawyer_id = (select auth.uid()) and c.client_id = target));
$$;

-- True when the request comes from an end user's JWT that is NOT an admin.
-- (Service-role calls and SQL-editor sessions have no auth.uid().)
create or replace function private.is_end_user_non_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select (select auth.uid()) is not null and not public.is_admin();
$$;

create or replace function private.try_int(value text)
returns integer
language sql
immutable
set search_path = ''
as $$
  select case when btrim(value) ~ '^\d{1,9}$' then btrim(value)::integer end;
$$;

-- -----------------------------------------------------------------------------
-- handle_new_user — creates profile (+ lawyer row + courts) on signup.
-- The client passes details as user metadata; the server decides the role:
-- only 'client' or 'lawyer' can ever be self-selected. Admins are promoted
-- manually (see docs/DATABASE.md).
-- -----------------------------------------------------------------------------
create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  meta   jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  v_role text  := case when meta ->> 'role' = 'lawyer' then 'lawyer' else 'client' end;
  v_name text  := nullif(btrim(left(meta ->> 'name', 120)), '');
begin
  if v_name is null then
    v_name := coalesce(nullif(split_part(coalesce(new.email, ''), '@', 1), ''), 'User');
  end if;

  insert into public.profiles (id, name, email, role)
  values (new.id, v_name, new.email, v_role);

  if v_role = 'lawyer' then
    insert into public.lawyers (
      id, name, email, city, specialty, sub_specialties,
      license_number, experience_years, fee
    ) values (
      new.id,
      v_name,
      new.email,
      coalesce(nullif(btrim(left(meta ->> 'city', 100)), ''), 'Unknown'),
      coalesce(nullif(btrim(left(meta ->> 'specialty', 100)), ''), 'General'),
      coalesce(btrim(left(meta ->> 'sub_specialties', 500)), ''),
      coalesce(btrim(left(meta ->> 'license_number', 60)), ''),
      least(coalesce(private.try_int(meta ->> 'experience_years'), 0), 80),
      least(coalesce(private.try_int(meta ->> 'fee'), 0), 10000000)
    );

    if jsonb_typeof(meta -> 'court_ids') = 'array' then
      insert into public.lawyer_courts (lawyer_id, court_id)
      select new.id, c.id
      from public.pakistan_courts c
      where c.is_active
        and c.id::text in (select jsonb_array_elements_text(meta -> 'court_ids'))
      on conflict do nothing;
    end if;
  end if;

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

-- Keep the copied email in sync when a user changes it in Auth.
create or replace function private.sync_user_email()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.profiles set email = new.email where id = new.id;
  update public.lawyers  set email = new.email where id = new.id;
  return new;
end;
$$;

create trigger on_auth_user_email_changed
  after update of email on auth.users
  for each row when (old.email is distinct from new.email)
  execute function private.sync_user_email();

-- -----------------------------------------------------------------------------
-- Column protection: end users cannot change privileged columns.
-- -----------------------------------------------------------------------------
create or replace function private.protect_profile_columns()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if private.is_end_user_non_admin() then
    if new.id <> old.id
       or new.role  is distinct from old.role
       or new.email is distinct from old.email
       or new.created_at <> old.created_at then
      raise exception 'You are not allowed to change id, role, email or created_at'
        using errcode = '42501';
    end if;
  end if;
  return new;
end;
$$;

create trigger profiles_protect_columns
  before update on public.profiles
  for each row execute function private.protect_profile_columns();

create or replace function private.protect_lawyer_columns()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if private.is_end_user_non_admin() then
    if new.id <> old.id
       or new.email is distinct from old.email
       or new.verification_status is distinct from old.verification_status
       or new.rejection_reason is distinct from old.rejection_reason
       or new.verified_at is distinct from old.verified_at
       or new.verified_by is distinct from old.verified_by
       or new.created_at <> old.created_at then
      raise exception 'Verification fields can only be changed by an admin'
        using errcode = '42501';
    end if;

    -- Changing the licence number re-opens verification.
    if new.license_number is distinct from old.license_number then
      new.verification_status := 'pending';
      new.verified_at := null;
      new.verified_by := null;
    end if;
  elsif new.verification_status is distinct from old.verification_status then
    -- Admin (or service) changed verification: stamp who/when.
    if new.verification_status = 'verified' then
      new.verified_at := now();
      new.verified_by := (select auth.uid());
      new.rejection_reason := null;
    else
      new.verified_at := null;
      new.verified_by := null;
    end if;
  end if;
  return new;
end;
$$;

create trigger lawyers_protect_columns
  before update on public.lawyers
  for each row execute function private.protect_lawyer_columns();

-- -----------------------------------------------------------------------------
-- Denormalised display data: profile edits propagate to lawyers and to the
-- name/image copies stored on appointments.
-- -----------------------------------------------------------------------------
create or replace function private.propagate_profile_changes()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (new.name, new.profile_image, new.phone, new.address, new.bio)
     is distinct from (old.name, old.profile_image, old.phone, old.address, old.bio) then

    update public.lawyers
       set name = new.name, profile_image = new.profile_image,
           phone = new.phone, address = new.address, bio = new.bio
     where id = new.id;

    update public.appointments
       set client_name = new.name, client_profile_image = new.profile_image
     where client_id = new.id
       and (client_name, client_profile_image) is distinct from (new.name, new.profile_image);

    update public.appointments
       set lawyer_name = new.name, lawyer_image = new.profile_image
     where lawyer_id = new.id
       and (lawyer_name, lawyer_image) is distinct from (new.name, new.profile_image);
  end if;
  return new;
end;
$$;

create trigger profiles_propagate_changes
  after update on public.profiles
  for each row execute function private.propagate_profile_changes();

-- -----------------------------------------------------------------------------
-- New chat message → update the conversation preview (server-side, so clients
-- never need UPDATE rights on conversations).
-- -----------------------------------------------------------------------------
create or replace function private.on_message_inserted()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.conversations
     set last_message      = left(new.content, 500),
         last_sender_id    = new.sender_id,
         last_message_time = new.created_at
   where id = new.conversation_id;
  return new;
end;
$$;

create trigger messages_update_conversation
  after insert on public.messages
  for each row execute function private.on_message_inserted();
