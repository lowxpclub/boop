# Location privacy: how boop. stores and shows where animals were seen

Read this before changing anything that reads or writes coordinates. These
rules are enforced in the database by
`supabase/migrations/20261212000300_phase2_location_privacy.sql` and tested in
`supabase/tests/database/03_location_privacy.test.sql`.

## The rules

1. **Clients never read raw coordinates.**
   - `public.scan_locations` has no client grants and no policies.
   - `sos_alerts.location` is insert-only for clients; it is left out of the
     select grant.
   - Coordinates come back only through two RPCs:
     `get_nearby_animals(lat, lng, radius_m)` and
     `get_recent_scans(animal_id)`.
2. **72-hour cutoff.** Both RPCs filter on
   `scanned_at > now() - private.location_retention()` (72 hours). Older
   points are never returned, even before they are purged.
3. **Purge.** The pg_cron job `boop-purge-expired-locations` runs every 15
   minutes. `private.purge_expired_locations()` sets `location` (and
   `accuracy_m`) to null on scans and SOS alerts older than 72 hours. The scan
   row itself, meaning that an animal was booped at a time, is kept.
4. **Exact or fuzzy.**
   - Exact points are shown only to verified caretakers: non-anonymous users
     whose `profiles.caretaker_verified_at` is set.
   - Everyone else, including anonymous guests, gets the centre of a 250 m
     grid cell (`private.fuzz_location`), labelled `approximate` with
     `precision_radius_m = 200`.
5. **No triangulation.** For fuzzy viewers, radius membership, `distance_m`
   and ordering are all computed from the cell centre, never from the exact
   point. Moving the query origin around therefore reveals nothing finer than
   the cell.

## Why a fixed grid, not random jitter

- **Random jitter averages out.** Fresh noise on every read means that
  repeated reads converge on the true point.
- **Snapping is stable.** The same point always maps to the same cell centre,
  so repeated reads add nothing.
- **The bound.** In a 250 m cell the true point is at most half the diagonal
  from the centre: about 177 m. That fits the brief's 150–200 m "fuzzy"
  range, and the app shows a 200 m circle.
- **Trade-off.** Animals that sit near a cell edge can appear to jump about
  250 m when they cross it. Two animals in the same cell show at the same
  point.

The grid is defined in metres. Latitude spacing is fixed (250 m in degrees),
and longitude spacing is scaled by the cosine of the cell's latitude band, so
cells stay roughly square. Within about 0.6° of the poles the scaling is
capped and cells get narrower, which does not matter for this app.

## Inputs and limits

| Input or limit | Behaviour |
|---|---|
| `lat`, `lng` | Must be finite and in range; otherwise error 22023. |
| `radius_m` | Clamped to 100–5000; null means 1000. |
| `get_nearby_animals` results | At most 100 rows. |
| `get_recent_scans` results | At most 50 rows. |
| Scans more than 5 minutes in the future | Rejected by a trigger (22023). |
| No session (`anon` role) | Error 42501. `EXECUTE` is granted to `authenticated` and `service_role` only. |

Both RPCs are `security definer` with `search_path = ''` and fully qualified
names.

## What this does not cover

- **Backups and point-in-time recovery.** Hosted Supabase backups (and PITR,
  if enabled) still hold coordinates after the purge, for the provider's
  retention period. This is not controllable from migrations.
- **Privileged access.** `service_role`, the dashboard SQL editor and anyone
  with database credentials can read raw rows until the purge runs.
- **Purge lag.** The cron schedule means a point can sit in the table up to
  about 15 minutes past 72 hours. The RPCs already hide it.
- **pg_cron must be available.** The migration enables it. Check that the job
  exists after deploying (`select * from cron.job;`).
- **Who can write scans.** No client path writes scans yet. Scan writes
  arrive with the scanner phase, and that phase must keep these rules.
