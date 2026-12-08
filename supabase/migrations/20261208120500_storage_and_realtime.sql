-- =============================================================================
-- LawLink · 06 · Storage bucket + policies, Realtime publication
-- =============================================================================

-- -----------------------------------------------------------------------------
-- profile-images: public-read bucket (avatars are shown to other users),
-- images only, max 2 MB. Users may only write under profiles/<their uid>/.
-- -----------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'profile-images',
  'profile-images',
  true,
  2097152,
  array['image/jpeg', 'image/png', 'image/webp', 'image/gif', 'image/heic']
)
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

create policy "profile-images: users upload to their own folder"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = 'profiles'
    and (storage.foldername(name))[2] = (select auth.uid())::text
  );

create policy "profile-images: users update their own files"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = 'profiles'
    and (storage.foldername(name))[2] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = 'profiles'
    and (storage.foldername(name))[2] = (select auth.uid())::text
  );

create policy "profile-images: users delete their own files"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = 'profiles'
    and (storage.foldername(name))[2] = (select auth.uid())::text
  );

-- Owners can list their own files (public URLs work without a SELECT policy;
-- upsert needs it to detect existing objects).
create policy "profile-images: users read their own files"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'profile-images'
    and (storage.foldername(name))[1] = 'profiles'
    and (storage.foldername(name))[2] = (select auth.uid())::text
  );

-- -----------------------------------------------------------------------------
-- Realtime: tables the app subscribes to with .stream(). RLS applies to
-- Realtime, so users only receive rows they can SELECT.
-- -----------------------------------------------------------------------------
alter publication supabase_realtime add table
  public.appointments,
  public.conversations,
  public.messages,
  public.notifications,
  public.lawyer_slots;
