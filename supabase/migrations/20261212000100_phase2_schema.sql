-- boop. Phase 2: core schema.
--
-- Grants and row level security live in 20261212000200_phase2_access.sql.
-- Location privacy (fuzzing, the 72 hour cutoff and the purge job) lives in
-- 20261212000300_phase2_location_privacy.sql.

create extension if not exists postgis with schema extensions;

-- Helpers that RLS policies and RPCs rely on. This schema is not exposed by
-- the Data API.
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

-- ---------------------------------------------------------------------------
-- Shared helpers
-- ---------------------------------------------------------------------------

-- A signed-in, non-anonymous user. Anonymous sign-ins ("browse as guest")
-- carry `is_anonymous: true` in their JWT and may only read.
create function private.is_full_user()
returns boolean
language sql
stable
set search_path = ''
as $$
  select auth.uid() is not null
     and coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) = false;
$$;

create function private.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- profiles: one row per auth user, created by a trigger on auth.users.
-- ---------------------------------------------------------------------------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  handle text unique check (handle ~ '^[a-z0-9_]{3,24}$'),
  display_name text check (char_length(btrim(display_name)) between 1 and 40),
  -- Set only by the service role (an admin) for now; see caretaker_vouches.
  caretaker_verified_at timestamptz,
  xp integer not null default 0 check (xp >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on column public.profiles.caretaker_verified_at is
  'Non-null means a verified caretaker, who sees exact recent locations. Service role only.';

create trigger profiles_touch_updated_at
  before update on public.profiles
  for each row execute function private.touch_updated_at();

create function private.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id) values (new.id) on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_auth_user();

-- Verified caretakers see exact locations. Anonymous sessions never count,
-- even if their profile was marked by mistake.
create function private.is_verified_caretaker()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select private.is_full_user()
     and exists (
       select 1
       from public.profiles p
       where p.id = auth.uid()
         and p.caretaker_verified_at is not null
     );
$$;

-- ---------------------------------------------------------------------------
-- animals and their tags
-- ---------------------------------------------------------------------------

create table public.animals (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(btrim(name)) between 1 and 40),
  species text not null check (species in ('dog', 'cat', 'other')),
  description text check (char_length(description) <= 280),
  status text not null default 'active'
    check (status in ('active', 'missing', 'rehomed', 'deceased')),
  created_by uuid default auth.uid() references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index animals_created_by_idx on public.animals (created_by);

create trigger animals_touch_updated_at
  before update on public.animals
  for each row execute function private.touch_updated_at();

-- A printed tag. `code` is the opaque token inside the QR code, so it is only
-- readable by the tag's creator and verified caretakers.
create table public.qr_tags (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^[A-Za-z0-9_-]{8,64}$'),
  animal_id uuid references public.animals (id) on delete set null,
  created_by uuid default auth.uid() references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  revoked_at timestamptz
);

create index qr_tags_animal_id_idx on public.qr_tags (animal_id);
create index qr_tags_created_by_idx on public.qr_tags (created_by);

-- ---------------------------------------------------------------------------
-- scan_locations: where and when an animal was booped.
--
-- Clients have no direct access. Coordinates are read only through the
-- privacy RPCs, and are cleared after the retention window.
-- ---------------------------------------------------------------------------

create table public.scan_locations (
  id uuid primary key default gen_random_uuid(),
  animal_id uuid not null references public.animals (id) on delete cascade,
  tag_id uuid references public.qr_tags (id) on delete set null,
  scanned_by uuid default auth.uid() references public.profiles (id) on delete set null,
  location extensions.geography(Point, 4326),
  accuracy_m real check (accuracy_m >= 0 and accuracy_m <= 10000),
  scanned_at timestamptz not null default now(),
  constraint scan_locations_accuracy_needs_location
    check (location is not null or accuracy_m is null)
);

create index scan_locations_location_idx
  on public.scan_locations using gist (location);
create index scan_locations_animal_recent_idx
  on public.scan_locations (animal_id, scanned_at desc);
create index scan_locations_scanned_at_idx
  on public.scan_locations (scanned_at) where location is not null;
create index scan_locations_tag_id_idx on public.scan_locations (tag_id);
create index scan_locations_scanned_by_idx on public.scan_locations (scanned_by);

-- A future timestamp would dodge the retention window, so reject it.
create function private.reject_future_scan()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.scanned_at > now() + interval '5 minutes' then
    raise exception 'scanned_at cannot be in the future' using errcode = '22023';
  end if;
  return new;
end;
$$;

create trigger scan_locations_reject_future
  before insert or update of scanned_at on public.scan_locations
  for each row execute function private.reject_future_scan();

-- ---------------------------------------------------------------------------
-- Care records
-- ---------------------------------------------------------------------------

create table public.feeding_logs (
  id uuid primary key default gen_random_uuid(),
  animal_id uuid not null references public.animals (id) on delete cascade,
  fed_by uuid default auth.uid() references public.profiles (id) on delete set null,
  food text check (char_length(food) <= 80),
  notes text check (char_length(notes) <= 280),
  fed_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  constraint feeding_logs_fed_at_not_future
    check (fed_at <= created_at + interval '5 minutes')
);

create index feeding_logs_animal_recent_idx
  on public.feeding_logs (animal_id, fed_at desc);
create index feeding_logs_fed_by_idx on public.feeding_logs (fed_by);

create table public.medical_records (
  id uuid primary key default gen_random_uuid(),
  animal_id uuid not null references public.animals (id) on delete cascade,
  recorded_by uuid default auth.uid() references public.profiles (id) on delete set null,
  kind text not null check (
    kind in ('vaccination', 'sterilization', 'deworming', 'vet_visit', 'injury', 'other')
  ),
  title text not null check (char_length(btrim(title)) between 1 and 80),
  notes text check (char_length(notes) <= 1000),
  occurred_on date not null,
  created_at timestamptz not null default now(),
  constraint medical_records_occurred_on_not_future
    check (occurred_on <= (created_at at time zone 'utc')::date + 1)
);

create index medical_records_animal_idx
  on public.medical_records (animal_id, occurred_on desc);
create index medical_records_recorded_by_idx on public.medical_records (recorded_by);

-- Points at an object in Supabase Storage. The bucket itself is not part of
-- Phase 2.
create table public.animal_photos (
  id uuid primary key default gen_random_uuid(),
  animal_id uuid not null references public.animals (id) on delete cascade,
  uploaded_by uuid default auth.uid() references public.profiles (id) on delete set null,
  storage_path text not null unique check (
    storage_path ~ '^[A-Za-z0-9_-][A-Za-z0-9/_.-]{0,254}$'
    and storage_path not like '%..%'
  ),
  caption text check (char_length(caption) <= 140),
  created_at timestamptz not null default now()
);

create index animal_photos_animal_idx on public.animal_photos (animal_id, created_at desc);
create index animal_photos_uploaded_by_idx on public.animal_photos (uploaded_by);

-- Badges a caretaker has earned. Awarded by the service role only.
create table public.badges (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id) on delete cascade,
  badge_key text not null check (badge_key ~ '^[a-z0-9_]{2,40}$'),
  awarded_at timestamptz not null default now(),
  unique (profile_id, badge_key)
);

-- ---------------------------------------------------------------------------
-- SOS alerts. `location` follows the same retention window as scans and is
-- never selectable by clients.
-- ---------------------------------------------------------------------------

create table public.sos_alerts (
  id uuid primary key default gen_random_uuid(),
  animal_id uuid references public.animals (id) on delete set null,
  raised_by uuid default auth.uid() references public.profiles (id) on delete set null,
  kind text not null check (kind in ('injured', 'sick', 'missing', 'danger', 'other')),
  message text check (char_length(message) <= 280),
  location extensions.geography(Point, 4326),
  status text not null default 'open' check (status in ('open', 'resolved', 'cancelled')),
  created_at timestamptz not null default now(),
  resolved_at timestamptz,
  resolved_by uuid references public.profiles (id) on delete set null,
  constraint sos_alerts_resolution_matches_status
    check ((status = 'open') = (resolved_at is null))
);

create index sos_alerts_location_idx on public.sos_alerts using gist (location);
create index sos_alerts_open_idx on public.sos_alerts (created_at desc) where status = 'open';
create index sos_alerts_created_at_idx on public.sos_alerts (created_at) where location is not null;
create index sos_alerts_animal_idx on public.sos_alerts (animal_id);
create index sos_alerts_raised_by_idx on public.sos_alerts (raised_by);
create index sos_alerts_resolved_by_idx on public.sos_alerts (resolved_by);

-- Alerts only move from open to resolved or cancelled, and the server
-- records who closed them and when.
create function private.sos_status_transition()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.status is distinct from old.status then
    if old.status <> 'open' or new.status = 'open' then
      raise exception 'an SOS alert can only move from open to resolved or cancelled'
        using errcode = '22023';
    end if;
    new.resolved_at := now();
    new.resolved_by := auth.uid();
  end if;
  return new;
end;
$$;

create trigger sos_alerts_status_transition
  before update on public.sos_alerts
  for each row execute function private.sos_status_transition();

-- ---------------------------------------------------------------------------
-- caretaker_vouches: a verified caretaker vouching for another person.
-- Vouches are recorded only; they do not verify anyone automatically yet.
-- ---------------------------------------------------------------------------

create table public.caretaker_vouches (
  voucher_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  vouchee_id uuid not null references public.profiles (id) on delete cascade,
  note text check (char_length(note) <= 280),
  created_at timestamptz not null default now(),
  primary key (voucher_id, vouchee_id),
  constraint caretaker_vouches_not_self check (voucher_id <> vouchee_id)
);

create index caretaker_vouches_vouchee_idx on public.caretaker_vouches (vouchee_id);
