-- boop. Phase 2: grants and row level security.
--
-- Supabase's default privileges give `anon` and `authenticated` every
-- privilege on new tables in `public`. Every table below starts from nothing
-- and gets back only what it needs, column by column for writes.
--
-- Who is who:
--   anon            no session. No table access at all.
--   authenticated   any session, including anonymous sign-ins ("guests").
--   full user       authenticated and not anonymous (private.is_full_user()).
--   verified        a full user whose profile has caretaker_verified_at.
--   service_role    server-side and admin work; bypasses RLS.

do $$
declare
  t text;
begin
  foreach t in array array[
    'profiles', 'animals', 'qr_tags', 'scan_locations', 'feeding_logs',
    'medical_records', 'animal_photos', 'badges', 'sos_alerts', 'caretaker_vouches'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from public, anon, authenticated', t);
    execute format('grant all on table public.%I to service_role', t);
  end loop;
end;
$$;

-- Helper functions: nothing is executable by default.
revoke all on function private.is_full_user() from public;
revoke all on function private.is_verified_caretaker() from public;
revoke all on function private.touch_updated_at() from public;
revoke all on function private.handle_new_auth_user() from public;
revoke all on function private.reject_future_scan() from public;
revoke all on function private.sos_status_transition() from public;
-- Policies run as the caller, so the caller needs these two.
grant execute on function private.is_full_user() to authenticated;
grant execute on function private.is_verified_caretaker() to authenticated;

-- ---------------------------------------------------------------------------
-- profiles: public handles; each person edits only their own name fields.
-- ---------------------------------------------------------------------------

grant select on public.profiles to authenticated;
grant update (handle, display_name) on public.profiles to authenticated;

create policy "profiles are readable by signed-in users"
  on public.profiles for select to authenticated
  using (true);

create policy "full users edit their own profile"
  on public.profiles for update to authenticated
  using (id = (select auth.uid()) and (select private.is_full_user()))
  with check (id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- animals
-- ---------------------------------------------------------------------------

grant select on public.animals to authenticated;
grant insert (name, species, description, status) on public.animals to authenticated;
grant update (name, species, description, status) on public.animals to authenticated;

create policy "animals are readable by signed-in users"
  on public.animals for select to authenticated
  using (true);

create policy "full users add animals as themselves"
  on public.animals for insert to authenticated
  with check ((select private.is_full_user()) and created_by = (select auth.uid()));

create policy "creators and verified caretakers edit animals"
  on public.animals for update to authenticated
  using (
    (select private.is_full_user())
    and (created_by = (select auth.uid()) or (select private.is_verified_caretaker()))
  )
  with check ((select private.is_full_user()));

-- ---------------------------------------------------------------------------
-- qr_tags: tag codes are bearer tokens, so only creators and verified
-- caretakers can read them.
-- ---------------------------------------------------------------------------

grant select on public.qr_tags to authenticated;
grant insert (code, animal_id) on public.qr_tags to authenticated;
grant update (animal_id, revoked_at) on public.qr_tags to authenticated;

create policy "creators and verified caretakers read tags"
  on public.qr_tags for select to authenticated
  using (
    (select private.is_full_user())
    and (created_by = (select auth.uid()) or (select private.is_verified_caretaker()))
  );

create policy "full users create tags as themselves"
  on public.qr_tags for insert to authenticated
  with check ((select private.is_full_user()) and created_by = (select auth.uid()));

create policy "creators and verified caretakers edit tags"
  on public.qr_tags for update to authenticated
  using (
    (select private.is_full_user())
    and (created_by = (select auth.uid()) or (select private.is_verified_caretaker()))
  )
  with check ((select private.is_full_user()));

-- ---------------------------------------------------------------------------
-- scan_locations: no client grants and no policies. Read through
-- public.get_nearby_animals and public.get_recent_scans only.
-- ---------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- feeding_logs: who fed whom and when is personal, so for now only the
-- feeder and verified caretakers can read a log.
-- ---------------------------------------------------------------------------

grant select, delete on public.feeding_logs to authenticated;
grant insert (animal_id, food, notes, fed_at) on public.feeding_logs to authenticated;

create policy "feeders and verified caretakers read feeding logs"
  on public.feeding_logs for select to authenticated
  using (
    (select private.is_full_user())
    and (fed_by = (select auth.uid()) or (select private.is_verified_caretaker()))
  );

create policy "full users log feedings as themselves"
  on public.feeding_logs for insert to authenticated
  with check ((select private.is_full_user()) and fed_by = (select auth.uid()));

create policy "feeders delete their own feeding logs"
  on public.feeding_logs for delete to authenticated
  using ((select private.is_full_user()) and fed_by = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- medical_records: written by verified caretakers; read by the recorder and
-- verified caretakers.
-- ---------------------------------------------------------------------------

grant select, delete on public.medical_records to authenticated;
grant insert (animal_id, kind, title, notes, occurred_on) on public.medical_records to authenticated;
grant update (kind, title, notes, occurred_on) on public.medical_records to authenticated;

create policy "recorders and verified caretakers read medical records"
  on public.medical_records for select to authenticated
  using (
    (select private.is_full_user())
    and (recorded_by = (select auth.uid()) or (select private.is_verified_caretaker()))
  );

create policy "verified caretakers add medical records"
  on public.medical_records for insert to authenticated
  with check ((select private.is_verified_caretaker()) and recorded_by = (select auth.uid()));

create policy "verified recorders edit their medical records"
  on public.medical_records for update to authenticated
  using ((select private.is_verified_caretaker()) and recorded_by = (select auth.uid()))
  with check (recorded_by = (select auth.uid()));

create policy "verified recorders delete their medical records"
  on public.medical_records for delete to authenticated
  using ((select private.is_verified_caretaker()) and recorded_by = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- animal_photos
-- ---------------------------------------------------------------------------

grant select, delete on public.animal_photos to authenticated;
grant insert (animal_id, storage_path, caption) on public.animal_photos to authenticated;

create policy "photos are readable by signed-in users"
  on public.animal_photos for select to authenticated
  using (true);

create policy "full users add photos as themselves"
  on public.animal_photos for insert to authenticated
  with check ((select private.is_full_user()) and uploaded_by = (select auth.uid()));

create policy "uploaders delete their own photos"
  on public.animal_photos for delete to authenticated
  using ((select private.is_full_user()) and uploaded_by = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- badges: readable by signed-in users, awarded by the service role.
-- ---------------------------------------------------------------------------

grant select on public.badges to authenticated;

create policy "badges are readable by signed-in users"
  on public.badges for select to authenticated
  using (true);

-- ---------------------------------------------------------------------------
-- sos_alerts: `location` is insert-only for clients. Use
-- `Prefer: return=minimal` (or select named columns) when inserting.
-- ---------------------------------------------------------------------------

grant select (id, animal_id, raised_by, kind, message, status, created_at, resolved_at, resolved_by)
  on public.sos_alerts to authenticated;
grant insert (animal_id, kind, message, location) on public.sos_alerts to authenticated;
grant update (status) on public.sos_alerts to authenticated;

create policy "raisers and verified caretakers read SOS alerts"
  on public.sos_alerts for select to authenticated
  using (
    (select private.is_full_user())
    and (raised_by = (select auth.uid()) or (select private.is_verified_caretaker()))
  );

create policy "full users raise SOS alerts as themselves"
  on public.sos_alerts for insert to authenticated
  with check ((select private.is_full_user()) and raised_by = (select auth.uid()));

create policy "raisers and verified caretakers close SOS alerts"
  on public.sos_alerts for update to authenticated
  using (
    (select private.is_full_user())
    and (raised_by = (select auth.uid()) or (select private.is_verified_caretaker()))
  )
  with check ((select private.is_full_user()));

-- ---------------------------------------------------------------------------
-- caretaker_vouches
-- ---------------------------------------------------------------------------

grant select, delete on public.caretaker_vouches to authenticated;
grant insert (vouchee_id, note) on public.caretaker_vouches to authenticated;

create policy "vouch parties and verified caretakers read vouches"
  on public.caretaker_vouches for select to authenticated
  using (
    (select private.is_full_user())
    and (
      voucher_id = (select auth.uid())
      or vouchee_id = (select auth.uid())
      or (select private.is_verified_caretaker())
    )
  );

create policy "verified caretakers vouch as themselves"
  on public.caretaker_vouches for insert to authenticated
  with check ((select private.is_verified_caretaker()) and voucher_id = (select auth.uid()));

create policy "vouchers withdraw their own vouches"
  on public.caretaker_vouches for delete to authenticated
  using ((select private.is_full_user()) and voucher_id = (select auth.uid()));
