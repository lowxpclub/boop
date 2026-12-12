-- Grants, function hardening and scheduling. Run with tool/db_test.sh.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(21);

-- Row level security everywhere ---------------------------------------------

select is(
  (select count(*)::int
     from pg_class c
     join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relkind = 'r'
      and c.relname in ('profiles', 'animals', 'qr_tags', 'scan_locations', 'feeding_logs',
                        'medical_records', 'animal_photos', 'badges', 'sos_alerts', 'caretaker_vouches')
      and c.relrowsecurity),
  10,
  'row level security is on for all ten tables'
);

select is(
  (select count(*)::int
     from pg_class c
     join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity),
  0,
  'no public table is left without row level security'
);

select is(
  (select count(*)::int from pg_views where schemaname = 'public'),
  0,
  'no views in public can bypass the location rules'
);

-- Table and column grants --------------------------------------------------

select is(
  (select count(*)::int from information_schema.role_table_grants
    where grantee in ('anon', 'PUBLIC') and table_schema = 'public'),
  0,
  'anon and PUBLIC have no table privileges in public'
);

select is(
  (select count(*)::int from information_schema.column_privileges
    where grantee in ('anon', 'PUBLIC') and table_schema = 'public'),
  0,
  'anon and PUBLIC have no column privileges in public'
);

select is(
  (select count(*)::int from information_schema.column_privileges
    where grantee = 'authenticated' and table_schema = 'public' and table_name = 'scan_locations'),
  0,
  'signed-in users have no direct access to scan_locations'
);

select ok(
  not has_column_privilege('authenticated', 'public.sos_alerts', 'location', 'SELECT'),
  'signed-in users cannot read SOS coordinates back'
);

select ok(
  not has_column_privilege('authenticated', 'public.profiles', 'caretaker_verified_at', 'UPDATE')
    and not has_column_privilege('authenticated', 'public.profiles', 'xp', 'UPDATE'),
  'signed-in users cannot verify themselves or grant themselves XP'
);

select ok(
  not has_table_privilege('authenticated', 'public.badges', 'INSERT')
    and not has_table_privilege('authenticated', 'public.badges', 'UPDATE'),
  'badges are awarded by the service role only'
);

select ok(
  not has_table_privilege('authenticated', 'public.animals', 'DELETE'),
  'animals cannot be deleted from the app'
);

-- Functions ----------------------------------------------------------------

select is(
  (select count(*)::int
     from pg_proc p
     join pg_namespace n on n.oid = p.pronamespace
    where n.nspname in ('public', 'private')
      and p.prosecdef
      and not coalesce(p.proconfig @> array['search_path=""'], false)),
  0,
  'every security definer function pins an empty search_path'
);

select ok(
  (select prosecdef from pg_proc
    where oid = 'public.get_nearby_animals(double precision, double precision, integer)'::regprocedure)
  and (select prosecdef from pg_proc where oid = 'public.get_recent_scans(uuid)'::regprocedure),
  'location RPCs run as security definer'
);

select ok(
  not has_function_privilege('anon', 'public.get_nearby_animals(double precision, double precision, integer)', 'EXECUTE')
    and not has_function_privilege('anon', 'public.get_recent_scans(uuid)', 'EXECUTE'),
  'anon cannot call the location RPCs'
);

select ok(
  has_function_privilege('authenticated', 'public.get_nearby_animals(double precision, double precision, integer)', 'EXECUTE')
    and has_function_privilege('authenticated', 'public.get_recent_scans(uuid)', 'EXECUTE'),
  'signed-in users, including guests, can call the location RPCs'
);

select ok(
  not has_function_privilege('authenticated', 'private.purge_expired_locations()', 'EXECUTE')
    and not has_function_privilege('authenticated', 'private.fuzz_location(extensions.geography)', 'EXECUTE')
    and not has_function_privilege('authenticated', 'private.handle_new_auth_user()', 'EXECUTE'),
  'signed-in users cannot call internal location or auth helpers'
);

select is(
  (select count(*)::int
     from pg_proc p
     join pg_namespace n on n.oid = p.pronamespace
    where n.nspname in ('public', 'private')
      and has_function_privilege('anon', p.oid, 'EXECUTE')),
  0,
  'anon cannot execute any boop function'
);

select ok(
  not has_schema_privilege('anon', 'private', 'USAGE'),
  'anon cannot use the private schema'
);

-- Scheduling ---------------------------------------------------------------

select is(
  (select schedule from cron.job where jobname = 'boop-purge-expired-locations'),
  '*/15 * * * *',
  'the coordinate purge runs every 15 minutes'
);

select is(
  (select command from cron.job where jobname = 'boop-purge-expired-locations'),
  'select private.purge_expired_locations()',
  'the cron job calls the purge function'
);

-- The anon role at runtime -------------------------------------------------

set local role anon;

select throws_ok(
  $$select count(*) from public.animals$$,
  '42501', null,
  'anon cannot read tables'
);

select throws_ok(
  $$select * from public.get_nearby_animals(12.97, 77.59, 1000)$$,
  '42501', null,
  'anon cannot call get_nearby_animals'
);

reset role;

select * from finish();
rollback;
