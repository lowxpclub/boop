-- boop. Phase 2: location privacy.
--
-- Rules, enforced here rather than in the app:
--   1. Clients never read public.scan_locations or sos_alerts.location
--      directly (see 20261212000200_phase2_access.sql).
--   2. The RPCs below only ever look at coordinates newer than 72 hours.
--   3. A pg_cron job clears coordinates once they pass 72 hours.
--   4. Verified caretakers see exact points. Everyone else, including
--      anonymous guests, sees the centre of a ~250 m grid cell, so the true
--      point is at most ~177 m away. Distances, radius filtering and ordering
--      for them use that cell centre too, so they cannot be used to
--      triangulate the exact point.
-- Background: docs/tracking/research/location-privacy.md

create extension if not exists pg_cron with schema pg_catalog;

create function private.location_retention()
returns interval
language sql
immutable
set search_path = ''
as $$ select interval '72 hours' $$;

-- Snap a point to the centre of its grid cell (~250 m x 250 m). Snapping,
-- unlike a random offset, gives the same answer every time for the same
-- place, so repeated scans or queries cannot be averaged back to the truth.
create function private.fuzz_location(p_location extensions.geography)
returns extensions.geography
language plpgsql
immutable
parallel safe
set search_path = ''
as $$
declare
  cell_m constant double precision := 250;
  metres_per_degree constant double precision := 111320;
  lat_step constant double precision := cell_m / metres_per_degree;
  lat double precision;
  lng double precision;
  lat_centre double precision;
  lng_step double precision;
  lng_centre double precision;
begin
  if p_location is null then
    return null;
  end if;

  lat := extensions.st_y(p_location::extensions.geometry);
  lng := extensions.st_x(p_location::extensions.geometry);

  lat_centre := -90 + (floor((lat + 90) / lat_step) + 0.5) * lat_step;
  lat_centre := least(greatest(lat_centre, -89.999), 89.999);

  -- A degree of longitude shrinks towards the poles, so the step in degrees
  -- grows to keep cells ~250 m wide. It is sized from the row centre so every
  -- point in a row shares the same cells.
  lng_step := cell_m / (metres_per_degree * greatest(cos(radians(lat_centre)), 0.01));
  lng_centre := -180 + (floor((lng + 180) / lng_step) + 0.5) * lng_step;
  if lng_centre > 180 then
    lng_centre := lng_centre - 360;
  end if;

  return extensions.st_setsrid(extensions.st_makepoint(lng_centre, lat_centre), 4326)::extensions.geography;
end;
$$;

-- Fuzzed points are at most ~177 m from the truth; clients draw this radius.
create function private.approximate_radius_m()
returns integer
language sql
immutable
set search_path = ''
as $$ select 200 $$;

-- ---------------------------------------------------------------------------
-- get_nearby_animals: animals whose latest scan in the last 72 hours is
-- within radius_m of (lat, lng). radius_m is clamped to 100..5000 and at
-- most 100 rows come back, nearest first.
-- ---------------------------------------------------------------------------

create function public.get_nearby_animals(
  lat double precision,
  lng double precision,
  radius_m integer default 1000
)
returns table (
  animal_id uuid,
  name text,
  species text,
  status text,
  last_seen_at timestamptz,
  location_lat double precision,
  location_lng double precision,
  location_precision text,
  precision_radius_m integer,
  distance_m integer
)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_cutoff constant timestamptz := now() - private.location_retention();
  v_exact boolean;
  v_radius integer;
  v_origin extensions.geography;
begin
  if auth.uid() is null then
    raise exception 'sign in or browse as a guest to see the nearby pack'
      using errcode = '42501';
  end if;

  -- NaN and infinities fail these range checks too.
  if get_nearby_animals.lat is null
     or get_nearby_animals.lng is null
     or not (get_nearby_animals.lat between -90 and 90)
     or not (get_nearby_animals.lng between -180 and 180) then
    raise exception 'lat must be between -90 and 90, and lng between -180 and 180'
      using errcode = '22023';
  end if;

  v_radius := least(greatest(coalesce(get_nearby_animals.radius_m, 1000), 100), 5000);
  v_exact := private.is_verified_caretaker();
  v_origin := extensions.st_setsrid(
    extensions.st_makepoint(get_nearby_animals.lng, get_nearby_animals.lat), 4326
  )::extensions.geography;

  return query
  with candidates as (
    -- Index-friendly prefilter on exact points. The extra 250 m covers the
    -- largest possible snap, so membership below depends only on the shown
    -- point.
    select distinct s.animal_id
    from public.scan_locations s
    where s.scanned_at > v_cutoff
      and s.location is not null
      and extensions.st_dwithin(s.location, v_origin, v_radius + 250)
  ),
  latest as (
    select c.animal_id, l.location, l.accuracy_m, l.scanned_at
    from candidates c
    cross join lateral (
      select s.location, s.accuracy_m, s.scanned_at
      from public.scan_locations s
      where s.animal_id = c.animal_id
        and s.scanned_at > v_cutoff
        and s.location is not null
      order by s.scanned_at desc
      limit 1
    ) l
  ),
  shown as (
    select
      l.animal_id,
      l.scanned_at,
      l.accuracy_m,
      case when v_exact then l.location else private.fuzz_location(l.location) end as point
    from latest l
  )
  select
    a.id,
    a.name,
    a.species,
    a.status,
    sh.scanned_at,
    extensions.st_y(sh.point::extensions.geometry),
    extensions.st_x(sh.point::extensions.geometry),
    case when v_exact then 'exact' else 'approximate' end,
    case
      when v_exact then ceil(coalesce(sh.accuracy_m, 0))::integer
      else private.approximate_radius_m()
    end,
    round(extensions.st_distance(sh.point, v_origin))::integer
  from shown sh
  join public.animals a on a.id = sh.animal_id
  where extensions.st_dwithin(sh.point, v_origin, v_radius)
  order by extensions.st_distance(sh.point, v_origin), a.id
  limit 100;
end;
$$;

-- ---------------------------------------------------------------------------
-- get_recent_scans: one animal's scans from the last 72 hours, newest first,
-- at most 50. Scanner identities are never returned; scanned_by_me lets a
-- person recognise their own boops.
-- ---------------------------------------------------------------------------

create function public.get_recent_scans(animal_id uuid)
returns table (
  scan_id uuid,
  scanned_at timestamptz,
  location_lat double precision,
  location_lng double precision,
  location_precision text,
  precision_radius_m integer,
  scanned_by_me boolean
)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_uid constant uuid := auth.uid();
  v_cutoff constant timestamptz := now() - private.location_retention();
  v_exact boolean;
begin
  if v_uid is null then
    raise exception 'sign in or browse as a guest to see recent boops'
      using errcode = '42501';
  end if;

  if get_recent_scans.animal_id is null then
    raise exception 'animal_id is required' using errcode = '22023';
  end if;

  v_exact := private.is_verified_caretaker();

  return query
  with shown as (
    select
      s.id,
      s.scanned_at,
      s.accuracy_m,
      s.scanned_by,
      case when v_exact then s.location else private.fuzz_location(s.location) end as point
    from public.scan_locations s
    where s.animal_id = get_recent_scans.animal_id
      and s.scanned_at > v_cutoff
      and s.location is not null
    order by s.scanned_at desc
    limit 50
  )
  select
    sh.id,
    sh.scanned_at,
    extensions.st_y(sh.point::extensions.geometry),
    extensions.st_x(sh.point::extensions.geometry),
    case when v_exact then 'exact' else 'approximate' end,
    case
      when v_exact then ceil(coalesce(sh.accuracy_m, 0))::integer
      else private.approximate_radius_m()
    end,
    coalesce(sh.scanned_by = v_uid, false)
  from shown sh
  order by sh.scanned_at desc;
end;
$$;

-- ---------------------------------------------------------------------------
-- Purge: clear coordinates older than the retention window. The scan rows
-- stay (without a location) so boop counts keep working.
-- ---------------------------------------------------------------------------

create function private.purge_expired_locations()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_cutoff constant timestamptz := now() - private.location_retention();
  v_scans integer;
  v_sos integer;
begin
  update public.scan_locations
     set location = null, accuracy_m = null
   where location is not null
     and scanned_at <= v_cutoff;
  get diagnostics v_scans = row_count;

  update public.sos_alerts
     set location = null
   where location is not null
     and created_at <= v_cutoff;
  get diagnostics v_sos = row_count;

  return v_scans + v_sos;
end;
$$;

revoke all on function private.location_retention() from public;
revoke all on function private.fuzz_location(extensions.geography) from public;
revoke all on function private.approximate_radius_m() from public;
revoke all on function private.purge_expired_locations() from public;

revoke all on function public.get_nearby_animals(double precision, double precision, integer)
  from public, anon, authenticated;
revoke all on function public.get_recent_scans(uuid) from public, anon, authenticated;
grant execute on function public.get_nearby_animals(double precision, double precision, integer)
  to authenticated, service_role;
grant execute on function public.get_recent_scans(uuid) to authenticated, service_role;

-- Every 15 minutes. Reads already stop at 72 hours; this bounds how long the
-- raw values stay in the table. Rescheduling by name keeps this idempotent.
select cron.schedule(
  'boop-purge-expired-locations',
  '*/15 * * * *',
  $$select private.purge_expired_locations()$$
);
