# BOOP-FEAT-0003: Phase 2 Supabase schema, location privacy, RLS and auth

**Legacy ID:** `FEAT-003` (same story; not a new allocation).

**Status:** In progress. The code is complete and tested locally; it has not
been deployed to a hosted Supabase project. The user asked for Phase 2 with
"Proceed to Phase 2".

## Context

The Phase 2 scope from the brief:

- **Tables.** Database migrations for profiles, animals, qr_tags,
  scan_locations (PostGIS `geography(Point,4326)`), feeding_logs,
  medical_records, animal_photos, badges, sos_alerts and caretaker_vouches.
- **Location RPCs.** PostGIS `get_nearby_animals(lat,lng,radius_m)` and
  `get_recent_scans(animal_id)`.
- **72-hour cutoff.** A database-level hard privacy cutoff (only scans newer
  than 72 hours are queried), plus a pg_cron job that cleans up coordinates.
- **Fuzzy locations.** Unverified users see locations fuzzed to 150–200 m;
  only verified caretakers see exact pins.
- **RLS** on every table.
- **Auth.** Supabase Auth with email and Google, plus anonymous browsing.

Out of scope: QR scanning, map or feed UI, and anything in Phase 3.

## What exists now

- **`supabase/migrations/`** (three files):
  - the schema;
  - grants and RLS;
  - the location-privacy RPCs and the cron job.
- **Database tests.** pgTAP tests in `supabase/tests/database/`, run by
  `tool/db_test.sh` against a throwaway `supabase/postgres` container. All
  87 assertions pass.
- **Flutter.**
  - `lib/core/backend/backend_config.dart`: the runtime config. It rejects
    secret keys and placeholders.
  - `lib/features/auth/`: the repository and the sign-in screen (email code,
    Google, browse as guest).
  - The Guide tab's account card.
  - Deep links for `club.lowxp.boop://login-callback` on Android and iOS.
- **`supabase/config.toml`** and an email template for local CLI use. These
  are unverified.

## Decisions

All of these are agent decisions. The user can override any of them.

- **Fuzzing.**
  - Fuzzy points snap to the centre of a 250 m grid cell, so they are at most
    about 177 m from the true point. The app shows a 200 m precision radius.
  - Distances and ordering use the fuzzed point.
  - See [research/location-privacy.md](../research/location-privacy.md).
- **Guests.**
  - Anonymous guests count as unverified, so they always get fuzzy
    locations.
  - They can read, but cannot write anything.
- **Verification.**
  - A profile is verified when `caretaker_verified_at` is set. Only the
    service role sets it, for example by an admin.
  - Vouches are recorded, but they do not verify anyone yet.
- **Read access.**
  - Feeding logs, medical records, SOS alerts and QR tag codes are readable
    only by their author and by verified caretakers.
  - Profiles, animals, photos and badges are readable by any session.
- **SOS location.** The location can be set on insert, but it can never be
  selected through the table API.
- **Sign-in.** Email uses a 6-digit code entered in the app; the link in the
  same email also works on the device. Google opens in the browser.

## Acceptance criteria

- [x] All ten tables exist, with RLS enabled and no default anon or
  authenticated privileges.
- [x] Coordinates are reachable only through the two RPCs.
- [x] The RPCs return nothing older than 72 hours and validate their inputs.
- [x] Unverified callers and guests get fuzzy points; verified caretakers
  get exact ones.
- [x] A pg_cron job clears expired coordinates.
- [x] Email-code, Google and guest sign-in work against a fake repository in
  widget tests.
- [ ] Migrations applied to a hosted Supabase project.
- [ ] Email, Google and anonymous sign-in checked end to end on a device.

## Open questions

- **Vouching.** Should vouches ever verify someone automatically? If so, how
  many?
- **Grid size.** Is 250 m cells (about 177 m worst case, shown as 200 m)
  right?
- **Care records.** Should unverified users see feeding or medical records
  for an animal, or only their own?
- **Guest upgrades.** When a guest signs in, should the anonymous account be
  upgraded in place, so it keeps any data? Today the guest session is
  replaced, which is harmless because guests cannot write.
- **Levels.** The XP-to-level curve is undecided. The Guide card shows real
  XP at LV 01.

## Remaining work

- Create the hosted Supabase project and apply the migrations. See the
  README's backend section.
- Configure Google OAuth, the redirect URLs, anonymous sign-ins and the email
  template in the dashboard.
- From the archived handoff: verify the intended linked target and existing
  migration state before deployment. A prior `db push` reached a stopped local
  stack; the suggested `--remote` route was not independently verified. Never
  push migrations automatically.
- Verify the email code template and SMTP delivery to non-team users. The
  handoff reported default-sender team/rate limits; check current provider
  limits rather than treating those historical numbers as current.
- Run the app with `env/supabase.json` on Android, iOS and the web, and check
  each sign-in method.
- Not part of Phase 2: a storage bucket for photos, Realtime, and client
  paths that write scans.
