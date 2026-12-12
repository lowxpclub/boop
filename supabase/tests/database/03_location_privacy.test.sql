-- Location privacy: fuzzing, the 72 hour cutoff and the purge. Run with
-- tool/db_test.sh.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(31);

-- People: V verified caretaker, U unverified, G an anonymous guest whose
-- profile was (wrongly) marked verified.
insert into auth.users (id, email, is_anonymous) values
  ('00000000-0000-0000-0000-0000000000a1', 'verified@test.local', false),
  ('00000000-0000-0000-0000-0000000000b2', 'unverified@test.local', false),
  ('00000000-0000-0000-0000-0000000000d4', null, true);

update public.profiles set caretaker_verified_at = now()
 where id in ('00000000-0000-0000-0000-0000000000a1', '00000000-0000-0000-0000-0000000000d4');

-- Everything is placed relative to one origin.
create temp table origin as
  select 'SRID=4326;POINT(77.5946 12.9716)'::extensions.geography as g;

create function pg_temp.near(metres double precision, bearing_deg double precision)
returns extensions.geography
language sql
as $$
  select extensions.st_project((select g from origin), metres, radians(bearing_deg))::extensions.geography
$$;

insert into public.animals (id, name, species) values
  ('10000000-0000-0000-0000-000000000001', 'Biscuit', 'dog'),   -- 300 m east, fresh
  ('10000000-0000-0000-0000-000000000002', 'Mochi', 'cat'),     -- at origin, 73 h old
  ('10000000-0000-0000-0000-000000000003', 'Pebble', 'dog'),    -- 20 km away
  ('10000000-0000-0000-0000-000000000004', 'Tiny', 'cat'),      -- 80 m north
  ('10000000-0000-0000-0000-000000000005', 'Ranger', 'dog');    -- 4.5 km south

insert into public.scan_locations (animal_id, scanned_by, location, accuracy_m, scanned_at) values
  ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-0000000000b2', pg_temp.near(300, 90), 12, now() - interval '1 hour'),
  ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-0000000000a1', pg_temp.near(900, 180), 30, now() - interval '2 hours'),
  ('10000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-0000000000b2', pg_temp.near(0, 0), 8, now() - interval '73 hours'),
  ('10000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-0000000000b2', pg_temp.near(20000, 45), 10, now() - interval '1 hour'),
  ('10000000-0000-0000-0000-000000000004', '00000000-0000-0000-0000-0000000000a1', pg_temp.near(80, 0), 5, now() - interval '10 minutes'),
  ('10000000-0000-0000-0000-000000000005', '00000000-0000-0000-0000-0000000000a1', pg_temp.near(4500, 180), 5, now() - interval '30 minutes');

-- A ring of animals 600 to 1400 m out, to check the fuzzed radius filter.
insert into public.animals (id, name, species)
select ('30000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid, 'Ring ' || i, 'cat'
  from generate_series(1, 72) i;
insert into public.scan_locations (animal_id, location, scanned_at)
select ('30000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
       pg_temp.near(600 + (i % 9) * 100, i * 5),
       now() - interval '20 minutes'
  from generate_series(1, 72) i;

create temp table seen (
  who text,
  animal_id uuid,
  location_lat double precision,
  location_lng double precision,
  location_precision text,
  precision_radius_m integer,
  distance_m integer
);
grant all on seen to authenticated;

create temp table true_point as
  select distinct on (animal_id) animal_id, location
    from public.scan_locations
   where scanned_at > now() - interval '72 hours' and location is not null
   order by animal_id, scanned_at desc;

-- V: exact ------------------------------------------------------------------

set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000a1","role":"authenticated","is_anonymous":false}';

insert into seen
select 'V', animal_id, location_lat, location_lng, location_precision, precision_radius_m, distance_m
  from public.get_nearby_animals(12.9716, 77.5946, 1000);

select throws_ok(
  $$select * from public.scan_locations$$,
  '42501', null,
  'verified caretakers still cannot read scan_locations directly'
);

select is(
  (select array_agg(animal_id order by distance_m) from public.get_nearby_animals(12.9716, 77.5946, 1)),
  array['10000000-0000-0000-0000-000000000004'::uuid],
  'a tiny radius is raised to 100 m'
);

select ok(
  not exists (
    select 1 from public.get_nearby_animals(12.9716, 77.5946, 1000000)
     where animal_id = '10000000-0000-0000-0000-000000000003'
  ) and exists (
    select 1 from public.get_nearby_animals(12.9716, 77.5946, 1000000)
     where animal_id = '10000000-0000-0000-0000-000000000005'
  ),
  'a huge radius is capped at 5 km'
);

select is(
  (select count(*)::int from public.get_recent_scans('10000000-0000-0000-0000-000000000001')
    where location_precision = 'exact'),
  2,
  'verified caretakers see exact recent scans'
);

reset role;

select is(
  (select location_precision from seen where who = 'V' and animal_id = '10000000-0000-0000-0000-000000000001'),
  'exact',
  'verified caretakers get exact pins'
);

select ok(
  (select extensions.st_distance(
            extensions.st_setsrid(extensions.st_makepoint(s.location_lng, s.location_lat), 4326)::extensions.geography,
            t.location) < 0.01
     from seen s join true_point t using (animal_id)
    where s.who = 'V' and s.animal_id = '10000000-0000-0000-0000-000000000001'),
  'the exact pin is the latest scan, not an older one'
);

select is(
  (select precision_radius_m from seen where who = 'V' and animal_id = '10000000-0000-0000-0000-000000000001'),
  12,
  'exact pins report the GPS accuracy'
);

select is(
  (select distance_m from seen where who = 'V' and animal_id = '10000000-0000-0000-0000-000000000001'),
  300,
  'exact distance is measured from the real point'
);

select ok(
  not exists (select 1 from seen where animal_id = '10000000-0000-0000-0000-000000000002'),
  'scans older than 72 hours are ignored even before the purge runs'
);

select ok(
  (select location is not null from public.scan_locations
    where animal_id = '10000000-0000-0000-0000-000000000002'),
  'the expired coordinate is still stored at this point, so the cutoff is doing the work'
);

select ok(
  not exists (select 1 from seen where animal_id = '10000000-0000-0000-0000-000000000003'),
  'animals outside the radius are not returned'
);

-- U: approximate ------------------------------------------------------------

set local role authenticated;
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000b2","role":"authenticated","is_anonymous":false}';

insert into seen
select 'U', animal_id, location_lat, location_lng, location_precision, precision_radius_m, distance_m
  from public.get_nearby_animals(12.9716, 77.5946, 1000);
insert into seen
select 'U2', animal_id, location_lat, location_lng, location_precision, precision_radius_m, distance_m
  from public.get_nearby_animals(12.9716, 77.5946, 1000);

select is(
  (select array_agg(distinct location_precision) from public.get_recent_scans('10000000-0000-0000-0000-000000000001')),
  array['approximate'],
  'unverified users get approximate recent scans'
);

select is(
  (select array_agg(scanned_by_me order by scanned_at desc)
     from public.get_recent_scans('10000000-0000-0000-0000-000000000001')),
  array[true, false],
  'recent scans flag the caller''s own boops without naming anyone else'
);

select is(
  (select count(*)::int from public.get_recent_scans('10000000-0000-0000-0000-000000000002')),
  0,
  'recent scans ignore anything older than 72 hours'
);

select throws_ok(
  $$select * from public.get_nearby_animals(91, 77.5946, 1000)$$,
  '22023', null,
  'latitude outside -90..90 is rejected'
);

select throws_ok(
  $$select * from public.get_nearby_animals('NaN'::double precision, 77.5946, 1000)$$,
  '22023', null,
  'NaN latitude is rejected'
);

select throws_ok(
  $$select * from public.get_nearby_animals(12.9716, null, 1000)$$,
  '22023', null,
  'a missing longitude is rejected'
);

set local request.jwt.claims = '';

select throws_ok(
  $$select * from public.get_nearby_animals(12.9716, 77.5946, 1000)$$,
  '42501', null,
  'a request with no user is rejected'
);

-- G: an anonymous guest ------------------------------------------------------

set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-0000000000d4","role":"authenticated","is_anonymous":true}';

insert into seen
select 'G', animal_id, location_lat, location_lng, location_precision, precision_radius_m, distance_m
  from public.get_nearby_animals(12.9716, 77.5946, 1000);

reset role;

select is(
  (select array_agg(distinct location_precision) from seen where who = 'U'),
  array['approximate'],
  'unverified users only get approximate pins'
);

select is(
  (select array_agg(distinct location_precision) from seen where who = 'G'),
  array['approximate'],
  'guests get approximate pins even if their profile is marked verified'
);

select is(
  (select array_agg(distinct precision_radius_m) from seen where who = 'U'),
  array[200],
  'approximate pins report a 200 m radius'
);

select is(
  (select count(*)::int from seen s join true_point t using (animal_id)
    where s.who = 'U'
      and extensions.st_distance(
            extensions.st_setsrid(extensions.st_makepoint(s.location_lng, s.location_lat), 4326)::extensions.geography,
            t.location) > 180),
  0,
  'approximate pins stay within about 177 m of the truth'
);

select is(
  (select count(*)::int from seen s join true_point t using (animal_id)
    where s.who = 'U'
      and extensions.st_distance(
            extensions.st_setsrid(extensions.st_makepoint(s.location_lng, s.location_lat), 4326)::extensions.geography,
            t.location) < 1),
  0,
  'approximate pins never land on the exact point'
);

select set_eq(
  $$select animal_id, location_lat, location_lng from seen where who = 'U'$$,
  $$select animal_id, location_lat, location_lng from seen where who = 'U2'$$,
  'approximate pins are stable between requests, so averaging gains nothing'
);

select set_eq(
  $$select animal_id from seen where who = 'U'$$,
  $$select t.animal_id from true_point t
     where extensions.st_dwithin(private.fuzz_location(t.location), (select g from origin), 1000)$$,
  'the radius filter uses the approximate point, not the exact one'
);

select ok(
  (select count(*) from seen s join true_point t using (animal_id)
    where s.who = 'U'
      and not extensions.st_dwithin(t.location, (select g from origin), 1000)) > 0
  or (select count(*) from true_point t
       where extensions.st_dwithin(t.location, (select g from origin), 1000)
         and t.animal_id not in (select animal_id from seen where who = 'U')) > 0,
  'the ring test really exercises the edge, where approximate and exact membership differ'
);

select is(
  (select count(*)::int from seen s
    where s.who = 'U'
      and abs(s.distance_m - extensions.st_distance(
            extensions.st_setsrid(extensions.st_makepoint(s.location_lng, s.location_lat), 4326)::extensions.geography,
            (select g from origin))) > 1),
  0,
  'approximate distances are measured from the approximate point'
);

-- Writes and the purge -----------------------------------------------------

select throws_ok(
  $$insert into public.scan_locations (animal_id, location, scanned_at) values
      ('10000000-0000-0000-0000-000000000001', 'SRID=4326;POINT(77.5946 12.9716)', now() + interval '1 day')$$,
  '22023', null,
  'future-dated scans cannot dodge the retention window'
);

insert into public.sos_alerts (kind, location, created_at)
values ('injured', 'SRID=4326;POINT(77.5946 12.9716)', now() - interval '80 hours');

select ok(
  private.purge_expired_locations() >= 2,
  'the purge clears expired scan and SOS coordinates'
);

select ok(
  (select location is null and accuracy_m is null from public.scan_locations
    where animal_id = '10000000-0000-0000-0000-000000000002')
  and not exists (
    select 1 from public.sos_alerts where location is not null and created_at <= now() - interval '72 hours'
  ),
  'expired coordinates are gone after the purge'
);

select is(
  (select count(*)::int from public.scan_locations
    where animal_id = '10000000-0000-0000-0000-000000000001' and location is not null),
  2,
  'fresh coordinates survive the purge'
);

select * from finish();
rollback;
