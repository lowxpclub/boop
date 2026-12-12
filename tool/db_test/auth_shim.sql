-- Test-only shim for tool/db_test.sh. Do not apply to a real project.
--
-- The bare supabase/postgres image ships older auth helpers than a real
-- Supabase project, where Supabase Auth's own migrations install these.
-- They are mirrored here so the boop migrations can be tested the way
-- PostgREST calls them, with the `request.jwt.claims` setting.

create or replace function auth.uid()
returns uuid
language sql
stable
as $$
  select coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')
  )::uuid
$$;

create or replace function auth.jwt()
returns jsonb
language sql
stable
as $$
  select coalesce(
    nullif(current_setting('request.jwt.claim', true), ''),
    nullif(current_setting('request.jwt.claims', true), '')
  )::jsonb
$$;

grant execute on function auth.jwt() to public;

-- Supabase Auth adds this column; the tests insert anonymous users with it.
alter table auth.users add column if not exists is_anonymous boolean not null default false;
