-- =============================================================================
-- LawLink · 01 · Core schema
-- Tables, constraints, indexes and updated_at triggers.
-- Column names intentionally match what the Flutter app and the `notify`
-- Edge Function already read/write, so no UI changes are needed.
-- =============================================================================

-- Internal helpers live in a schema that PostgREST does NOT expose.
create schema if not exists private;
revoke all on schema private from public;

-- -----------------------------------------------------------------------------
-- Shared trigger: keep updated_at current
-- -----------------------------------------------------------------------------
create or replace function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- -----------------------------------------------------------------------------
-- profiles — one row per auth user (created by trigger, never by the client)
-- -----------------------------------------------------------------------------
create table public.profiles (
  id             uuid primary key references auth.users (id) on delete cascade,
  name           text not null check (char_length(name) between 1 and 120),
  email          text,
  role           text not null default 'client' check (role in ('client', 'lawyer', 'admin')),
  phone          text check (char_length(phone) <= 30),
  address        text check (char_length(address) <= 300),
  bio            text check (char_length(bio) <= 2000),
  profile_image  text check (char_length(profile_image) <= 1000),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
comment on table public.profiles is 'Public profile for every user. role is server-controlled.';
create index profiles_role_idx on public.profiles (role);

-- -----------------------------------------------------------------------------
-- pakistan_courts — reference data (read by the signup screen before login)
-- -----------------------------------------------------------------------------
create table public.pakistan_courts (
  id          uuid primary key default gen_random_uuid(),
  province    text not null,
  city        text not null,
  area        text,
  court_name  text not null,
  court_type  text not null,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  unique (province, city, court_name)
);
create index pakistan_courts_active_sort_idx
  on public.pakistan_courts (province, city, court_name) where is_active;

-- -----------------------------------------------------------------------------
-- lawyers — professional profile; verification fields are admin-only
-- -----------------------------------------------------------------------------
create table public.lawyers (
  id                   uuid primary key references public.profiles (id) on delete cascade,
  name                 text not null check (char_length(name) between 1 and 120),
  email                text,
  city                 text not null default 'Unknown' check (char_length(city) <= 100),
  specialty            text not null default 'General' check (char_length(specialty) <= 100),
  sub_specialties      text not null default '' check (char_length(sub_specialties) <= 500),
  court_type           text,                         -- legacy; superseded by lawyer_courts
  license_number       text not null default '' check (char_length(license_number) <= 60),
  experience_years     integer not null default 0 check (experience_years between 0 and 80),
  fee                  integer not null default 0 check (fee between 0 and 10000000),
  phone                text,
  address              text,
  bio                  text,
  profile_image        text,
  verification_status  text not null default 'pending'
                         check (verification_status in ('pending', 'verified', 'rejected')),
  rejection_reason     text check (char_length(rejection_reason) <= 1000),
  verified_at          timestamptz,
  verified_by          uuid references public.profiles (id) on delete set null,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now()
);
create index lawyers_verified_directory_idx
  on public.lawyers (city, specialty) where verification_status = 'verified';
create index lawyers_status_created_idx on public.lawyers (verification_status, created_at desc);

-- -----------------------------------------------------------------------------
-- lawyer_courts — courts a lawyer practices in
-- -----------------------------------------------------------------------------
create table public.lawyer_courts (
  lawyer_id   uuid not null references public.lawyers (id) on delete cascade,
  court_id    uuid not null references public.pakistan_courts (id) on delete restrict,
  created_at  timestamptz not null default now(),
  primary key (lawyer_id, court_id)
);
create index lawyer_courts_court_idx on public.lawyer_courts (court_id);

-- -----------------------------------------------------------------------------
-- lawyer_slots — bookable availability
--   is_booked = true while a pending OR approved appointment holds the slot.
-- -----------------------------------------------------------------------------
create table public.lawyer_slots (
  id          uuid primary key default gen_random_uuid(),
  lawyer_id   uuid not null references public.lawyers (id) on delete cascade,
  slot_date   date not null,
  slot_time   text not null check (char_length(slot_time) between 1 and 20), -- e.g. '10:00 AM'
  is_booked   boolean not null default false,
  created_at  timestamptz not null default now(),
  unique (lawyer_id, slot_date, slot_time)
);
create index lawyer_slots_available_idx
  on public.lawyer_slots (lawyer_id, slot_date) where not is_booked;

-- -----------------------------------------------------------------------------
-- appointments — created/changed ONLY through RPCs (see migration 04)
--   client_name / client_profile_image / lawyer_name / lawyer_image are
--   denormalised display copies maintained server-side.
-- -----------------------------------------------------------------------------
create table public.appointments (
  id                    uuid primary key default gen_random_uuid(),
  client_id             uuid not null references public.profiles (id) on delete cascade,
  lawyer_id             uuid not null references public.lawyers (id) on delete cascade,
  slot_id               uuid references public.lawyer_slots (id) on delete set null,
  appointment_date      date not null,
  slot_time             text,
  meeting_type          text not null default 'online' check (meeting_type in ('online', 'office')),
  notes                 text not null default '' check (char_length(notes) <= 2000),
  status                text not null default 'pending'
                          check (status in ('pending', 'approved', 'rejected', 'cancelled', 'completed')),
  client_name           text,
  client_profile_image  text,
  lawyer_name           text,
  lawyer_image          text,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  check (client_id <> lawyer_id)
);
-- The atomic double-booking guard: one live appointment per slot.
create unique index appointments_one_active_per_slot
  on public.appointments (slot_id) where status in ('pending', 'approved');
create index appointments_client_date_idx on public.appointments (client_id, appointment_date desc);
create index appointments_lawyer_date_idx on public.appointments (lawyer_id, appointment_date desc);
create index appointments_lawyer_status_idx on public.appointments (lawyer_id, status);

-- -----------------------------------------------------------------------------
-- conversations / messages — 1:1 client ↔ lawyer chat
-- -----------------------------------------------------------------------------
create table public.conversations (
  id                 uuid primary key default gen_random_uuid(),
  client_id          uuid not null references public.profiles (id) on delete cascade,
  lawyer_id          uuid not null references public.lawyers (id) on delete cascade,
  last_message       text not null default '',
  last_sender_id     uuid references public.profiles (id) on delete set null,
  last_message_time  timestamptz not null default now(),
  created_at         timestamptz not null default now(),
  unique (client_id, lawyer_id),
  check (client_id <> lawyer_id)
);
create index conversations_client_recent_idx on public.conversations (client_id, last_message_time desc);
create index conversations_lawyer_recent_idx on public.conversations (lawyer_id, last_message_time desc);

create table public.messages (
  id               uuid primary key default gen_random_uuid(),
  conversation_id  uuid not null references public.conversations (id) on delete cascade,
  sender_id        uuid not null references public.profiles (id) on delete cascade,
  receiver_id      uuid not null references public.profiles (id) on delete cascade,
  content          text not null check (char_length(btrim(content)) between 1 and 4000),
  is_seen          boolean not null default false,
  created_at       timestamptz not null default now(),
  check (sender_id <> receiver_id)
);
create index messages_conversation_created_idx on public.messages (conversation_id, created_at);
create index messages_unread_idx on public.messages (receiver_id, conversation_id) where not is_seen;

-- -----------------------------------------------------------------------------
-- notifications — in-app inbox (written only by the notify Edge Function)
-- -----------------------------------------------------------------------------
create table public.notifications (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  title       text not null check (char_length(title) <= 200),
  body        text not null check (char_length(body) <= 2000),
  type        text not null default 'general',
  related_id  uuid,
  is_read     boolean not null default false,
  created_at  timestamptz not null default now()
);
create index notifications_user_created_idx on public.notifications (user_id, created_at desc);
create index notifications_user_unread_idx on public.notifications (user_id) where not is_read;
-- Makes notify idempotent: one notification per (recipient, event type, record).
create unique index notifications_dedupe_idx
  on public.notifications (user_id, type, related_id) where related_id is not null;

-- -----------------------------------------------------------------------------
-- device_tokens — FCM tokens, one row per device
-- -----------------------------------------------------------------------------
create table public.device_tokens (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users (id) on delete cascade,
  fcm_token   text not null unique check (char_length(fcm_token) between 20 and 4096),
  platform    text not null default 'web' check (platform in ('web', 'android', 'ios', 'other')),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index device_tokens_user_idx on public.device_tokens (user_id);

-- -----------------------------------------------------------------------------
-- meeting_notes — lawyer's notes per appointment (private_notes never shown to client)
-- -----------------------------------------------------------------------------
create table public.meeting_notes (
  id                  uuid primary key default gen_random_uuid(),
  appointment_id      uuid not null unique references public.appointments (id) on delete cascade,
  lawyer_id           uuid not null references public.lawyers (id) on delete cascade,
  client_id           uuid not null references public.profiles (id) on delete cascade,
  case_summary        text check (char_length(case_summary) <= 10000),
  meeting_discussion  text check (char_length(meeting_discussion) <= 10000),
  documents_required  text check (char_length(documents_required) <= 5000),
  next_hearing        date,
  private_notes       text check (char_length(private_notes) <= 10000),
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);
create index meeting_notes_lawyer_idx on public.meeting_notes (lawyer_id);
create index meeting_notes_client_idx on public.meeting_notes (client_id);

-- -----------------------------------------------------------------------------
-- updated_at triggers
-- -----------------------------------------------------------------------------
create trigger profiles_set_updated_at      before update on public.profiles
  for each row execute function private.set_updated_at();
create trigger lawyers_set_updated_at       before update on public.lawyers
  for each row execute function private.set_updated_at();
create trigger appointments_set_updated_at  before update on public.appointments
  for each row execute function private.set_updated_at();
create trigger device_tokens_set_updated_at before update on public.device_tokens
  for each row execute function private.set_updated_at();
create trigger meeting_notes_set_updated_at before update on public.meeting_notes
  for each row execute function private.set_updated_at();
