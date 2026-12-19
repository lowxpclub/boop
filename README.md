# boop.

**boop a tag. look out for the pack.** A neighbourhood pet and stray care app by
[lowxp.club](https://lowxp.club), built with Flutter for Android, iOS and a
lightweight web build (app id `club.lowxp.boop`).

## Status: Phase 2 (backend and accounts)

- **Phase 1** shipped the project scaffold, the lowxp.club design system, the
  retro splash and the four-tab HUD shell.
- **Phase 2** adds:
  - the Supabase database: tables, row level security and location privacy;
  - sign-in with an email code, Google, or as a guest.

Scanning, the map and the feed are still later phases. Their tabs say so on
screen, and none of them shows invented live data.

| Surface | What works now |
|---|---|
| Start screen | Dithered dusk sky with pixel stars, `boop.` wordmark, dog and cat duo, `LV 01` loader, **TAP TO ENTER**; enters on its own about 1.2 s after loading |
| Nearby | Illustrated block tagged `PREVIEW · NOT LIVE` and an empty pack card |
| Boop (centre key) | SCAN TAG / TAG STUDIO toggle, viewfinder placeholder, `BOOP A TAG` (a dry run that logs nothing), manual code marked SOON |
| Feed | ALL / DOGS / CATS / SOS filters over an empty feed |
| Guide | Account card that shows your status (offline, not signed in, guest, or verified or unverified member), SIGN IN / SIGN OUT, LV 01 with your real XP, and a 0-day streak. Also the Dusk / Warm Paper switch and the field guide outline |
| Sign in (`/sign-in`) | Email code, CONTINUE WITH GOOGLE, BROWSE AS GUEST. If the build has no backend config it explains why and shows the run command |

The theme switch (the mode chip in the header, or the Studio theme card on Guide)
is in memory only and resets to Dusk on relaunch.

## Toolchain

| Tool | Version |
|---|---|
| Flutter | 3.50.3 (stable; pinned in [`.fvmrc`](.fvmrc)) |
| Dart | 3.14.3 (bundled with Flutter) |
| flutter_riverpod | 3.3.2 |
| go_router | 17.5.0 |
| supabase_flutter | 2.18.5 (supabase 2.16.6, gotrue 2.27.3, postgrest 2.9.2) |
| flutter_lints | 6.0.0 |

Minimums are iOS 15 and the Flutter default Android minSdk.

## Commands

Use Flutter 3.50.3 directly if it is already installed. If you use FVM, run
`fvm install` from the repository root and use `fvm flutter` in place of
`flutter` below.

```sh
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter devices
flutter run -d <device-id>          # e.g. emulator-5554 or a simulator UDID
flutter build web --release         # output: build/web
```

Flutter 3.50.3 reports informational deprecations for the current Material
and Cupertino imports. Analysis still fails on warnings and errors.

## Backend (Supabase)

The app runs without a backend. Accounts then show as offline, and the
sign-in screen explains what is missing. To connect it:

1. **Create a Supabase project and apply the migrations** in
   `supabase/migrations/`, in filename order. Use the Supabase CLI
   (`supabase link`, then `supabase db push`) or paste them into the SQL
   editor. They enable `postgis` and `pg_cron`.
2. **Configure Auth in the dashboard.** These steps were not done or verified
   from this repository:
   - Enable **Anonymous sign-ins**.
   - Enable the **Google** provider with your OAuth client.
   - Add `club.lowxp.boop://login-callback` and your web origin (for example
     `http://localhost:3000`) to **Redirect URLs**.
   - Edit the **Magic link** and **Confirm signup** email templates so they
     include `{{ .Token }}`. The app signs in with that code. See
     `supabase/templates/sign_in_code.html`.
3. **Create your local config.** Copy `env/supabase.example.json` to
   `env/supabase.json`, then fill in the project URL and the **publishable**
   (or legacy anon) key. `env/*.json` is gitignored. The app refuses secret
   and service-role keys.
4. **Run the app:**
   ```sh
   flutter run --dart-define-from-file=env/supabase.json
   flutter run -d chrome --web-port 3000 --dart-define-from-file=env/supabase.json
   ```

`supabase/config.toml` mirrors these settings for a local `supabase start`.
It has not been checked with the CLI.

### Database tests

The pgTAP suites in `supabase/tests/database/` run against a throwaway
`supabase/postgres` container. They need Docker, but not the Supabase CLI:

```sh
tool/db_test.sh                                     # all suites
tool/db_test.sh supabase/tests/database/02_rls.test.sql
```

Set `DOCKER` if your docker command differs, and `BOOP_DB_IMAGE` to choose
another image (the default is `supabase/postgres:17.12.0.006`).

### Location privacy

- Raw coordinates are never readable from the app.
- `get_nearby_animals` and `get_recent_scans` return only points from the
  last 72 hours.
- Exact points go only to verified caretakers. Everyone else gets a spot
  within about 200 m.
- A pg_cron job clears coordinates older than 72 hours.

See
[docs/tracking/research/location-privacy.md](docs/tracking/research/location-privacy.md).

## Layout

```
lib/
  main.dart                 entry point: backend config, Supabase init, ProviderScope
  core/                     app, router (GoRouter), HUD shell, backend config
  theme/                    palette, typography, ThemeData, mode controller
  widgets/lowxp/            reusable lowxp.club components
  features/
    splash/ map/ scanner/ feed/ tips/   Phase 1 screens
    auth/                               Phase 2 accounts (email code, Google, guest)
    animals/ community/ sos/            reserved for later phases
assets/fonts/               Fredoka and JetBrains Mono (OFL)
supabase/                   migrations, pgTAP tests, config.toml, email template
env/                        supabase.example.json (copy to supabase.json; ignored)
tool/                       generate_app_icons.py, db_test.sh
test/                       widget tests
docs/                       product index, ideas inbox, work tracker
```

The design system is documented in [DESIGN.md](DESIGN.md) and the product
context in [PRODUCT.md](PRODUCT.md). Planned work and open decisions are
tracked in [docs/tracking/INDEX.md](docs/tracking/INDEX.md).

## Platform notes

- **iOS:** the Runner uses the UIScene lifecycle (`FlutterSceneDelegate` and
  `FlutterImplicitEngineDelegate`). The iOS 27 SDK refuses to launch apps
  without it.
- **iOS on Xcode 27:** Flutter 3.38.7 failed to build for the simulator
  because it tried to verify multiple architectures in one `lipo` call.
  Flutter 3.50.3 checks them individually, but the simulator build has not
  been revalidated. `flutter run -d <simulator-udid>` builds only the
  active architecture.
- **App icon:** a minimal `b.` mark on deep plum for Android (adaptive, with
  a themed-icon layer), iOS and web. Regenerate it with
  `python3 tool/generate_app_icons.py` (needs Pillow).
- **Haptics:** these do nothing on the web.
- **Sign-in redirects:** Android has an intent filter and iOS has a
  `CFBundleURLTypes` entry, both for `club.lowxp.boop://login-callback`.
  Android release builds now declare the `INTERNET` permission. These
  redirects have not yet been tested on a device.
