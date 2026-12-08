-- =============================================================================
-- LawLink · database security tests (pgTAP)
-- Run locally:  supabase test db
-- Everything runs in one transaction and is rolled back.
-- =============================================================================
begin;
create extension if not exists pgtap with schema extensions;
set search_path to public, extensions;

select plan(48);

-- -----------------------------------------------------------------------------
-- Fixtures (as the postgres superuser, like the Auth service would)
--   A, B = clients · L = lawyer (to be verified) · P = lawyer (stays pending)
--   AD   = admin
-- -----------------------------------------------------------------------------
insert into auth.users (id, email, raw_user_meta_data) values
  ('aaaaaaaa-0000-0000-0000-000000000001', 'a@test.dev', '{"name":"Client A","role":"admin"}'),
  ('bbbbbbbb-0000-0000-0000-000000000002', 'b@test.dev', '{"name":"Client B"}'),
  ('cccccccc-0000-0000-0000-000000000003', 'l@test.dev', jsonb_build_object(
      'name', 'Lawyer L', 'role', 'lawyer', 'city', 'Lahore', 'specialty', 'Family',
      'experience_years', '7', 'fee', '5000', 'license_number', 'LHC-123',
      'court_ids', (select jsonb_agg(id) from (select id from public.pakistan_courts
                                               where city = 'Lahore' limit 2) c))),
  ('dddddddd-0000-0000-0000-000000000004', 'p@test.dev', '{"name":"Lawyer P","role":"lawyer","fee":"abc"}'),
  ('eeeeeeee-0000-0000-0000-000000000005', 'ad@test.dev', '{"name":"Admin"}');

update public.profiles set role = 'admin' where id = 'eeeeeeee-0000-0000-0000-000000000005';
update public.lawyers set verification_status = 'verified' where id = 'cccccccc-0000-0000-0000-000000000003';

insert into public.lawyer_slots (id, lawyer_id, slot_date, slot_time) values
  ('f0000000-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000003', current_date + 3, '10:00 AM'),
  ('f0000000-0000-0000-0000-000000000002', 'dddddddd-0000-0000-0000-000000000004', current_date + 3, '11:00 AM'),
  ('f0000000-0000-0000-0000-000000000003', 'cccccccc-0000-0000-0000-000000000003', current_date + 4, '12:00 PM');

-- ---------------------------------------------------------------- signup trigger
select is((select count(*)::int from public.profiles), 5, 'signup trigger creates a profile per user');
select is((select role from public.profiles where id = 'aaaaaaaa-0000-0000-0000-000000000001'),
          'client', 'self-selected "admin" role is downgraded to client');
select is((select count(*)::int from public.lawyers), 2, 'lawyer signups create lawyer rows');
select is((select count(*)::int from public.lawyer_courts
           where lawyer_id = 'cccccccc-0000-0000-0000-000000000003'), 2, 'courts from metadata are saved');
select is((select fee from public.lawyers where id = 'dddddddd-0000-0000-0000-000000000004'),
          0, 'non-numeric fee metadata falls back to 0');

-- ---------------------------------------------------------------- anon
set local role anon;
select is((select count(*)::int from public.pakistan_courts), 44, 'anon can read the court list');
select throws_ok($$ select * from public.profiles $$, '42501', null, 'anon cannot read profiles');
select throws_ok($$ select public.book_appointment('f0000000-0000-0000-0000-000000000001') $$,
                 '42501', null, 'anon cannot call book_appointment');
reset role;

-- ---------------------------------------------------------------- client A
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-0000-0000-000000000001","role":"authenticated"}', true);
set local role authenticated;

select throws_ok($$ update public.profiles set role = 'admin' where id = auth.uid() $$,
                 '42501', null, 'client cannot promote themselves');
select lives_ok($$ update public.profiles set name = 'Client A2', phone = '0300' where id = auth.uid() $$,
                'client can edit own profile');
select is((select count(*)::int from public.profiles where id = 'bbbbbbbb-0000-0000-0000-000000000002'),
          0, 'client cannot see another client');
select is((select count(*)::int from public.lawyers), 1, 'client sees only verified lawyers');
select is((select count(*)::int from public.lawyer_slots), 2, 'client sees only verified lawyers'' slots');
select throws_ok($$ insert into public.appointments (client_id, lawyer_id, appointment_date)
                    values (auth.uid(), 'cccccccc-0000-0000-0000-000000000003', current_date) $$,
                 '42501', null, 'client cannot insert appointments directly');
select lives_ok($$ select public.book_appointment('f0000000-0000-0000-0000-000000000001', 'online', 'Need advice') $$,
                'client books a slot via RPC');
select throws_ok($$ select public.book_appointment('f0000000-0000-0000-0000-000000000002') $$,
                 'P0001', 'This lawyer is not accepting bookings.', 'cannot book an unverified lawyer');
select throws_ok($$ select public.book_appointment('f0000000-0000-0000-0000-000000000001', 'teleport') $$,
                 '22023', null, 'meeting type is validated');
select results_eq($$ with u as (update public.lawyer_slots set is_booked = false returning 1)
                     select count(*)::int from u $$, array[0], 'client cannot update slots');
select throws_ok($$ insert into public.notifications (user_id, title, body)
                    values ('bbbbbbbb-0000-0000-0000-000000000002', 'x', 'spam') $$,
                 '42501', null, 'client cannot create notifications');
select lives_ok($$ insert into public.conversations (client_id, lawyer_id)
                   values (auth.uid(), 'cccccccc-0000-0000-0000-000000000003') $$,
                'client can start a chat with a verified lawyer');
select throws_ok($$ insert into public.conversations (client_id, lawyer_id)
                    values (auth.uid(), 'dddddddd-0000-0000-0000-000000000004') $$,
                 '42501', null, 'client cannot start a chat with an unverified lawyer');
select lives_ok($$ insert into public.messages (conversation_id, sender_id, receiver_id, content)
                   select id, auth.uid(), lawyer_id, 'Hello' from public.conversations $$,
                'client sends a message');
select is((select last_message from public.conversations), 'Hello', 'trigger updates conversation preview');
select throws_ok($$ insert into public.messages (conversation_id, sender_id, receiver_id, content)
                    select id, lawyer_id, client_id, 'spoofed' from public.conversations $$,
                 '42501', null, 'cannot send a message as someone else');
select lives_ok($$ insert into storage.objects (bucket_id, name)
                   values ('profile-images', 'profiles/aaaaaaaa-0000-0000-0000-000000000001/avatar.png') $$,
                'user can upload into their own avatar folder');
select throws_ok($$ insert into storage.objects (bucket_id, name)
                    values ('profile-images', 'profiles/bbbbbbbb-0000-0000-0000-000000000002/avatar.png') $$,
                 '42501', null, 'user cannot upload into someone else''s folder');
select lives_ok($$ select public.register_device_token(repeat('t', 40), 'android') $$,
                'client registers a device token');
reset role;

-- ---------------------------------------------------------------- client B
select set_config('request.jwt.claims', '{"sub":"bbbbbbbb-0000-0000-0000-000000000002","role":"authenticated"}', true);
set local role authenticated;
select throws_ok($$ select public.book_appointment('f0000000-0000-0000-0000-000000000001') $$,
                 'P0001', 'This slot is already booked.', 'double booking is rejected');
select is((select count(*)::int from public.appointments), 0, 'client cannot see others'' appointments');
select is((select count(*)::int from public.messages), 0, 'outsider cannot read the chat');
select throws_ok($$ select public.set_appointment_status((select id from public.appointments limit 1), 'approved') $$,
                 null, null, 'client cannot approve appointments');
select lives_ok($$ select public.register_device_token(repeat('t', 40), 'web') $$,
                'shared-device token is re-assigned to the new user');
select is((select count(*)::int from public.device_tokens), 1, 'B now owns the token');
reset role;

-- ---------------------------------------------------------------- pending lawyer P
select set_config('request.jwt.claims', '{"sub":"dddddddd-0000-0000-0000-000000000004","role":"authenticated"}', true);
set local role authenticated;
select throws_ok($$ update public.lawyers set verification_status = 'verified' where id = auth.uid() $$,
                 '42501', null, 'pending lawyer cannot verify themselves');
reset role;

-- ---------------------------------------------------------------- lawyer L
select set_config('request.jwt.claims', '{"sub":"cccccccc-0000-0000-0000-000000000003","role":"authenticated"}', true);
set local role authenticated;
select is((select unread_count from public.conversation_summaries), 1,
          'conversation_summaries shows the lawyer''s unread count');
select lives_ok($$ select public.set_appointment_status((select id from public.appointments limit 1), 'approved') $$,
                'lawyer approves the appointment');
select throws_ok($$ select public.set_appointment_status((select id from public.appointments limit 1), 'approved') $$,
                 'P0001', null, 'invalid status transition is rejected');
select throws_ok($$ update public.messages set content = 'edited' $$,
                 '42501', null, 'message content is immutable');
select lives_ok($$ insert into public.meeting_notes (appointment_id, lawyer_id, client_id, case_summary, private_notes)
                   select id, lawyer_id, client_id, 'Summary', 'SECRET' from public.appointments limit 1 $$,
                'lawyer writes meeting notes');
select results_eq($$ with d as (delete from public.lawyer_slots where id = 'f0000000-0000-0000-0000-000000000001' returning 1)
                     select count(*)::int from d $$, array[0], 'lawyer cannot delete a booked slot');
reset role;

-- ---------------------------------------------------------------- client A again: notes
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-0000-0000-000000000001","role":"authenticated"}', true);
set local role authenticated;
select is((select count(*)::int from public.meeting_notes), 0, 'client cannot read the notes table (private notes)');
select is((select case_summary from public.get_shared_meeting_note((select id from public.appointments limit 1))),
          'Summary', 'client reads shared note fields via RPC');
reset role;

-- ---------------------------------------------------------------- admin
select set_config('request.jwt.claims', '{"sub":"eeeeeeee-0000-0000-0000-000000000005","role":"authenticated"}', true);
set local role authenticated;
select is((select count(*)::int from public.lawyers), 2, 'admin sees all lawyers');
select lives_ok($$ update public.lawyers set verification_status = 'verified'
                   where id = 'dddddddd-0000-0000-0000-000000000004' $$, 'admin verifies a lawyer');
reset role;
select isnt((select verified_by from public.lawyers where id = 'dddddddd-0000-0000-0000-000000000004'),
            null, 'verification is stamped with the admin id');

-- ---------------------------------------------------------------- denormalised data
select set_config('request.jwt.claims', '{"sub":"cccccccc-0000-0000-0000-000000000003","role":"authenticated"}', true);
set local role authenticated;
select lives_ok($$ update public.profiles set name = 'Lawyer L Renamed' where id = auth.uid() $$,
                'lawyer renames themselves');
reset role;
select is((select lawyer_name from public.appointments limit 1), 'Lawyer L Renamed',
          'profile changes propagate to appointments');

select set_config('request.jwt.claims', '{"sub":"cccccccc-0000-0000-0000-000000000003","role":"authenticated"}', true);
set local role authenticated;
update public.lawyers set license_number = 'LHC-999' where id = auth.uid();
reset role;
select is((select verification_status from public.lawyers where id = 'cccccccc-0000-0000-0000-000000000003'),
          'pending', 'changing the licence number re-opens verification');

select * from finish();
rollback;
