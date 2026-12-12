-- Row level security behaviour per kind of user. Run with tool/db_test.sh.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(35);

-- People: V verified caretaker, U unverified, O another unverified user,
-- G an anonymous guest.
insert into auth.users (id, email, is_anonymous) values
  ('00000000-0000-0000-0000-0000000000a1', 'verified@test.local', false),
  ('00000000-0000-0000-0000-0000000000b2', 'unverified@test.local', false),
  ('00000000-0000-0000-0000-0000000000c3', 'other@test.local', false),
  ('00000000-0000-0000-0000-0000000000d4', null, true);

update public.profiles set caretaker_verified_at = now()
 where id = '00000000-0000-0000-0000-0000000000a1';

insert into public.animals (id, name, species, created_by) values
  ('10000000-0000-0000-0000-000000000001', 'Biscuit', 'dog', '00000000-0000-0000-0000-0000000000a1'),
  ('10000000-0000-0000-0000-000000000002', 'Mochi', 'cat', '00000000-0000-0000-0000-0000000000b2');

select is(
  (select count(*)::int from public.profiles where id::text like '00000000-0000-0000-0000-0000000000%'),
  4,
  'a profile is created for every new auth user'
);

-- U: an unverified, full user ----------------------------------------------

set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000b2","role":"authenticated","is_anonymous":false}';

select lives_ok(
  $$update public.profiles set display_name = 'Mochi fan', handle = 'mochi_fan'
     where id = '00000000-0000-0000-0000-0000000000b2'$$,
  'people can rename themselves'
);

with changed as (
  update public.profiles set display_name = 'hijacked'
   where id = '00000000-0000-0000-0000-0000000000c3'
  returning 1
)
select is((select count(*)::int from changed), 0, 'people cannot edit someone else''s profile');

select throws_ok(
  $$update public.profiles set caretaker_verified_at = now() where id = '00000000-0000-0000-0000-0000000000b2'$$,
  '42501', null,
  'people cannot verify themselves'
);

select throws_ok(
  $$update public.profiles set xp = 9999 where id = '00000000-0000-0000-0000-0000000000b2'$$,
  '42501', null,
  'people cannot grant themselves XP'
);

select lives_ok(
  $$insert into public.animals (name, species) values ('Pudding', 'cat')$$,
  'full users can add an animal'
);

select is(
  (select created_by from public.animals where name = 'Pudding'),
  '00000000-0000-0000-0000-0000000000b2'::uuid,
  'a new animal is owned by whoever added it'
);

select throws_ok(
  $$insert into public.animals (name, species, created_by) values
      ('Fake', 'dog', '00000000-0000-0000-0000-0000000000c3')$$,
  '42501', null,
  'nobody can add an animal on someone else''s behalf'
);

with changed as (
  update public.animals set description = 'mine now'
   where id = '10000000-0000-0000-0000-000000000001'
  returning 1
)
select is((select count(*)::int from changed), 0, 'unverified users cannot edit animals they did not add');

select throws_ok(
  $$delete from public.animals where name = 'Pudding'$$,
  '42501', null,
  'animals cannot be deleted from the app'
);

select lives_ok(
  $$insert into public.qr_tags (code, animal_id) values ('MOCHI-TAG-0001', '10000000-0000-0000-0000-000000000002')$$,
  'full users can create a tag'
);

select lives_ok(
  $$insert into public.feeding_logs (animal_id, food) values ('10000000-0000-0000-0000-000000000002', 'kibble')$$,
  'full users can log a feeding'
);

select throws_ok(
  $$insert into public.medical_records (animal_id, kind, title, occurred_on) values
      ('10000000-0000-0000-0000-000000000002', 'vaccination', 'Rabies', current_date)$$,
  '42501', null,
  'unverified users cannot add medical records'
);

select throws_ok(
  $$insert into public.animal_photos (animal_id, storage_path) values
      ('10000000-0000-0000-0000-000000000002', 'animals/../../secrets.png')$$,
  '23514', null,
  'photo paths cannot climb out of their folder'
);

select throws_ok(
  $$insert into public.badges (profile_id, badge_key) values ('00000000-0000-0000-0000-0000000000b2', 'legend')$$,
  '42501', null,
  'people cannot award themselves badges'
);

select throws_ok(
  $$insert into public.caretaker_vouches (vouchee_id) values ('00000000-0000-0000-0000-0000000000c3')$$,
  '42501', null,
  'unverified users cannot vouch'
);

select lives_ok(
  $$insert into public.sos_alerts (animal_id, kind, message, location) values
      ('10000000-0000-0000-0000-000000000002', 'injured',
       'limping near the gate', 'SRID=4326;POINT(77.5946 12.9716)')$$,
  'full users can raise an SOS with a location'
);

select throws_ok(
  $$select location from public.sos_alerts$$,
  '42501', null,
  'SOS coordinates cannot be read back'
);

select throws_ok(
  $$update public.sos_alerts set resolved_at = now() where message = 'limping near the gate'$$,
  '42501', null,
  'resolution time is set by the server, not the client'
);

-- O: another unverified user -------------------------------------------------

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000c3","role":"authenticated","is_anonymous":false}';

select is(
  (select count(*)::int from public.qr_tags), 0,
  'tag codes are hidden from other unverified users'
);

select is(
  (select count(*)::int from public.feeding_logs), 0,
  'feeding logs are hidden from other unverified users'
);

select is(
  (select count(*)::int from public.sos_alerts), 0,
  'SOS alerts are hidden from other unverified users'
);

-- G: an anonymous guest -----------------------------------------------------

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000d4","role":"authenticated","is_anonymous":true}';

select is(
  (select count(*)::int from public.animals), 3,
  'guests can browse animals'
);

select throws_ok(
  $$insert into public.animals (name, species) values ('Ghost', 'cat')$$,
  '42501', null,
  'guests cannot add animals'
);

select throws_ok(
  $$insert into public.feeding_logs (animal_id) values ('10000000-0000-0000-0000-000000000002')$$,
  '42501', null,
  'guests cannot log feedings'
);

with changed as (
  update public.profiles set display_name = 'guest'
   where id = '00000000-0000-0000-0000-0000000000d4'
  returning 1
)
select is((select count(*)::int from changed), 0, 'guests cannot edit their profile');

-- V: a verified caretaker ---------------------------------------------------

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000a1","role":"authenticated","is_anonymous":false}';

select is(
  (select count(*)::int from public.qr_tags), 1,
  'verified caretakers can see tags'
);

select lives_ok(
  $$insert into public.medical_records (animal_id, kind, title, occurred_on) values
      ('10000000-0000-0000-0000-000000000002', 'vaccination', 'Rabies', current_date)$$,
  'verified caretakers can add medical records'
);

select lives_ok(
  $$update public.sos_alerts set status = 'resolved' where message = 'limping near the gate'$$,
  'verified caretakers can resolve an SOS'
);

select is(
  (select resolved_by from public.sos_alerts where message = 'limping near the gate'),
  '00000000-0000-0000-0000-0000000000a1'::uuid,
  'the server records who resolved the SOS'
);

select throws_ok(
  $$update public.sos_alerts set status = 'open' where message = 'limping near the gate'$$,
  '22023', null,
  'a closed SOS cannot be reopened'
);

select lives_ok(
  $$insert into public.caretaker_vouches (vouchee_id, note) values
      ('00000000-0000-0000-0000-0000000000b2', 'feeds the gate pack daily')$$,
  'verified caretakers can vouch for someone'
);

-- Vouch visibility -----------------------------------------------------------

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000b2","role":"authenticated","is_anonymous":false}';

select is(
  (select count(*)::int from public.caretaker_vouches), 1,
  'people can see vouches they received'
);

select is(
  (select count(*)::int from public.medical_records), 0,
  'unverified users cannot read medical records they did not write'
);

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000c3","role":"authenticated","is_anonymous":false}';

select is(
  (select count(*)::int from public.caretaker_vouches), 0,
  'vouches between other people stay hidden'
);

reset role;

select * from finish();
rollback;
