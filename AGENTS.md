# AGENTS.md

This is the shared source of truth for AI coding agents working in this
repository. `CLAUDE.md` and `.github/copilot-instructions.md` only point here.

## Overview

**boop.** by lowxp.club (`club.lowxp.boop`) is a Flutter app for Android, iOS
and a lightweight Web build. It helps neighbours care for local pets and
strays: you "boop" (scan) a tag, see the nearby pack, follow a feed, and learn
care basics. The tagline is "boop a tag. look out for the pack."

**Current state: Phase 2.**

- **Phase 1:** the scaffold, the lowxp.club design system, the splash screen
  and a four-tab HUD shell.
- **Phase 2:** the Supabase schema, row level security, the
  location-privacy RPCs and accounts (email code, Google, guest). See
  [BOOP-FEAT-0003](docs/tracking/stories/BOOP-FEAT-0003-phase-2-backend-auth.md).

QR scanning, the map and feed UI, SOS and community are later phases. Do not
start a new phase unless the user explicitly asks for it.

- [PRODUCT.md](PRODUCT.md) covers product context, voice and honesty rules.
- [DESIGN.md](DESIGN.md) covers the design system.
- [README.md](README.md) covers status, commands and platform notes.

## Toolchain (verified)

| Tool | Version |
|---|---|
| Flutter | 3.38.7 stable, the user's shared SDK |
| Dart | 3.10.7 (`sdk: ^3.10.7`) |
| flutter_riverpod | 3.3.2 |
| go_router | 17.5.0 |
| supabase_flutter | 2.18.5 (supabase 2.16.6, gotrue 2.27.3, postgrest 2.9.2, app_links 7.0.0) |
| DB test image | `supabase/postgres:17.12.0.006` (Postgres 17, PostGIS 3.3.7, pg_cron 1.6.4, pgTAP 1.3.3) |
| flutter_lints | 6.0.0 (the analysis options add no custom rules) |
| Xcode | 27.2 (iOS 27.2 simulator) |

Do not upgrade the shared Flutter SDK or change its global config.
flutter_riverpod 3.5.0 and go_router 18.2.0 need Dart ^3.12, so they are out
of reach until the SDK moves.

## Module map

```
lib/main.dart                 reads BackendConfig, starts Supabase if configured, ProviderScope + BoopApp
lib/core/backend/             BackendConfig (SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY dart-defines, validation)
lib/core/app.dart             MaterialApp.router; theme follows lowxpModeProvider
lib/core/router/              routes.dart (BoopRoutes paths), app_router.dart (routerProvider)
lib/core/shell/               HudShell + BottomHud (4 tabs), HudHeader/ModeChip, HudPage, LostSignalScreen
lib/theme/                    LowxpPalette (ThemeExtension), LowxpType/LowxpFonts, LowxpTheme, LowxpMode + controller
lib/widgets/lowxp/            reusable components; import through the lowxp.dart barrel
lib/features/<f>/presentation Phase 1 screens: splash, map (Nearby), scanner (Boop), feed, tips (Guide)
lib/features/auth/            AuthRepository (Supabase + unconfigured), providers, SignInScreen (/sign-in)
lib/features/{animals,community,sos}/  README.md placeholders only (later phases)
supabase/migrations/          Phase 2 schema, grants + RLS, location-privacy RPCs + pg_cron purge
supabase/tests/database/      pgTAP suites (access, RLS, location privacy)
supabase/config.toml          local CLI config (unverified) + templates/sign_in_code.html
env/supabase.example.json     template for the ignored env/supabase.json
assets/fonts/                 Fredoka (variable) + JetBrains Mono, with OFL licence files
tool/generate_app_icons.py    regenerates launcher/web icons (needs Pillow)
tool/db_test.sh               runs the pgTAP suites in a throwaway supabase/postgres container
tool/db_test/auth_shim.sql    test-only stand-ins for GoTrue's auth.uid()/auth.jwt()
test/                         app_shell_test.dart (shell, routing, mode), lowxp_widgets_test.dart (components),
                              auth_flow_test.dart (fake AuthRepository), backend_config_test.dart
android/ ios/ web/            platform runners
```

## Conventions

- **Feature-first layout.** A new feature goes in
  `lib/features/<feature>/` with `presentation/` (and `data/` or `domain/` only
  when a real need appears). Shared visual parts belong in
  `lib/widgets/lowxp/`.
- **State management.** Use Riverpod 3 `Provider` and `NotifierProvider`; see
  `routerProvider` and `lowxpModeProvider`. Do not add another state library.
- **Routing.** GoRouter with `StatefulShellRoute` for the tabs. Route paths
  live only in `BoopRoutes`, and unknown routes go to `LostSignalScreen`.
- **Colour.** Read colours through `LowxpPalette.of(context)`. Never hardcode
  hex values in widgets; `LowxpSwatch` holds the raw brand values. Every
  colour must work in both Dusk and Warm Paper.
- **Type.** Use `LowxpType` styles: Fredoka for display, JetBrains Mono for
  UI and HUD text. Fredoka is variable, so bold styles also need
  `FontVariation('wght', …)`.
- **Motion and haptics.**
  - Wrap durations in `LowxpMotion.of(context, …)` so reduce-motion is
    honoured.
  - Trigger haptics through `LowxpHaptics` (tick, press, boop, ready). Do not
    call `HapticFeedback` directly.
  - Repeating animations must stop when their widget is offscreen.
- **Accessibility.**
  - Give meaningful custom painters and composite controls a `Semantics`
    label.
  - Exclude decorative stars, sprites and kana from semantics.
  - Stand-alone `Semantics` wrappers use `container: true`.
  - Keep tap targets at 48dp or larger, with text contrast of at least 4.5:1
    in both modes.
- **Honesty.** Placeholder screens must say plainly that a feature is not live
  yet. Never show invented live data (pets, distances, counts or streaks above
  zero). See PRODUCT.md.
- **Backend and privacy.**
  - Every database change is a new migration in `supabase/migrations/`.
    Never edit a migration that may already be deployed.
  - Each table starts with every privilege revoked. Grant writes column by
    column, and keep RLS on.
  - `security definer` functions use `set search_path = ''` and fully
    qualified names, and revoke `EXECUTE` from `public`.
  - Coordinates follow
    [research/location-privacy.md](docs/tracking/research/location-privacy.md).
    Never add a view, policy, grant or RPC that returns raw or old
    coordinates.
  - Add pgTAP tests for any change to access or privacy.
- **Config and secrets.**
  - Backend settings come only from `--dart-define-from-file=env/supabase.json`.
  - Never commit real keys, and never put a secret or service-role key in
    the app; `BackendConfig` rejects them.
  - When the config is missing, the app must still run and explain what is
    missing.
- **Comments.** Comment only what needs clarifying. Run `dart format` before
  finishing.

## Working rules

- **Make focused changes.** Touch only what the task needs. Every bug fix
  needs a regression test that fails without the fix. Preserve platform
  behaviour, especially the iOS UIScene setup and the native launch colours.
- **Keep docs current.** Update README.md, DESIGN.md or PRODUCT.md in the same
  change as any user-visible, design-system or product-rule change.
- **Keep the studio reference current.** When code/design changes alter visual
  language, foundational theme tokens, palette or font roles, reusable
  components, or recurring interaction/motion patterns documented in
  `../docs/DESIGN-REFERENCE.md`, update its affected section and verify source
  links and values in the same change. Routine single-screen layout, copy or
  content changes need no update. Distinguish implemented facts from ideas;
  project design docs remain authoritative. The reference is an optional
  overview, not a component library, and is local-only, not version-controlled.
  If unavailable in a standalone checkout, record the needed update in the
  owning work item or completion report for later.
- **Search before reading.**
  - Use `rg` or `rg -n` to find the code, then view only the relevant line
    ranges.
  - Filter noisy output, for example `flutter test 2>&1 | tail -20` or
    `flutter analyze | head -40`.
- **Look locally before searching the web.** Read package sources in
  `~/.pub-cache/hosted/pub.dev/<package>-<version>/` and the Flutter SDK source
  first. They match the pinned versions exactly; the web docs may not.
- **Stop after two attempts at the same failure.** Report what you tried and
  the exact blocker instead of looping.
- **Treat visual and device checks as opt-in.** Screenshots, visual previews,
  emulator or simulator runs and full platform builds happen only when the task
  or user asks. Otherwise rely on focused tests and analysis, and state
  plainly which checks you did not perform.
- **Ask before changing dependencies.** Do not add, upgrade or remove
  packages without approval.

## Commands

| Purpose | Command |
|---|---|
| Install dependencies | `flutter pub get` |
| Format | `dart format lib test` |
| Check formatting | `dart format --output=none --set-exit-if-changed lib test` |
| Analyse | `flutter analyze` |
| Run all tests | `flutter test` |
| Run one test file | `flutter test test/app_shell_test.dart` |
| Run one test by name | `flutter test test/app_shell_test.dart --plain-name "mode chip switches"` |
| Project check | `dart format --output=none --set-exit-if-changed lib test && flutter analyze && flutter test` |
| Database tests (needs Docker) | `tool/db_test.sh`, or `tool/db_test.sh supabase/tests/database/02_rls.test.sql` |

These commands are opt-in:

- `flutter devices`, then `flutter run -d <device-id>` (an emulator id or a
  simulator UDID)
- `flutter build web --release`, which writes to `build/web`
- `flutter run --dart-define-from-file=env/supabase.json`, which needs a
  hosted project and a filled-in env file

### Writing tests

- Tests disable animations by default through `FakeAccessibilityFeatures`.
  See the `_boot` helper in `test/app_shell_test.dart`.
- The star field, pulse and cursor animations repeat forever, so
  `pumpAndSettle` never settles once animations are on. Step frames
  explicitly instead, with repeated `tester.pump(const Duration(milliseconds: 50))`.

### Optional tools (installed on the dev machine)

| Tool | Use |
|---|---|
| `rg` | Code search. |
| `jq` | Inspect JSON, for example `jq . .claude/settings.json`. |
| `sips` | Check image dimensions: `sips -g pixelWidth -g pixelHeight <png>`. |
| `ffmpeg` / `ffprobe` | Pull frames from screen recordings, for transient states like the splash. |
| `adb` | Lives at `~/Library/Android/sdk/platform-tools/adb`. Use `adb -s <id> exec-out screencap -p > shot.png` for screenshots, and `adb shell am start -n club.lowxp.boop/.MainActivity` to launch. |
| `xcrun simctl` | `simctl io <udid> screenshot shot.png` and `recordVideo`. simctl cannot inject taps. |
| `git diff --check` | Catches whitespace errors in tracked changes. This folder is an independent Git repository with commit history. |
| `docker` | Runs `tool/db_test.sh`. See Known issues for this machine's Colima setup. |

## Known issues (verified)

- **iOS simulator builds on Xcode 27.** `flutter build ios --simulator` fails
  because Xcode 27's `lipo -verify_arch` rejects the universal
  (arm64 + x86_64) `Flutter.framework`. `flutter run -d <simulator-udid>`
  works, because it builds only the active architecture.
- **iOS 27 needs the UIScene lifecycle.** `ios/Runner/AppDelegate.swift` and
  `Info.plist` (`UIApplicationSceneManifest`) follow Flutter's UIScene
  template. Do not revert them.
- **Theme choice is not persisted.** It is held in memory only and resets to
  Dusk on relaunch.
- **Haptics do nothing on the web.**
- **Docker on this machine.** It runs through Colima, but
  `~/.docker/config.json` names a missing `desktop` credential helper. Run the
  database tests with:

  ```sh
  DOCKER_CONFIG=<dir with {} config.json> DOCKER_HOST=unix://$HOME/.colima/default/docker.sock tool/db_test.sh
  ```

  The docker CLI comes from mise: `DOCKER="mise x docker-cli@29.10.1 -- docker"`.
- **The `supabase/postgres` image is not GoTrue.**
  - Its `auth.uid()` reads only the old GUC, `auth.jwt()` is missing, and
    `auth.users` has no `is_anonymous` column.
  - `tool/db_test/auth_shim.sql` patches all three, for tests only. Keep it
    out of `supabase/`.
- **Supabase is not deployed.**
  - No hosted project, Google provider, redirect URLs or email template has
    been configured from here.
  - Auth has been tested only against a fake repository.

## Docs and tracking

Start at [docs/README.md](docs/README.md). Follow the self-contained
[workflow](docs/WORKFLOW.md): IDs use `BOOP-<TYPE>-<NNNN>`, with legacy
aliases in [LEGACY_IDS.md](docs/tracking/LEGACY_IDS.md).
When present, `../AGENTS.md` supplies workspace coordination, not required
startup context. Commit, push or open a PR only when explicitly asked; run
Git inside this repo.

- **Where things live.**
  - Current behaviour: [README.md](README.md), [PRODUCT.md](PRODUCT.md) and
    [DESIGN.md](DESIGN.md), indexed from
    [docs/product/](docs/product/README.md).
  - Processed ideas: [docs/intent/THOUGHTS.md](docs/intent/THOUGHTS.md).
  - Raw/manual input: workspace `../notes/inbox/boop/`; without the workspace,
    local ignored `tmp/notes-inbox/` (not backed up).
  - Processed context and decision navigation: [notes](docs/notes/README.md)
    and [decisions](docs/decisions/README.md).
  - Work items: [docs/tracking/INDEX.md](docs/tracking/INDEX.md).
- **Check documentation impact** after every change. If user-visible
  behaviour, design or platform notes changed, update the owning doc in the
  same change.
- **Maintain the tracker.**
  - Set the story's status when you start and finish work, and move finished
    stories to `docs/tracking/done/`.
  - Record decisions and open questions in the story.
  - Take new IDs from the "Next free IDs" line in INDEX.md, and never reuse
    one.
- **Organise new thoughts.**
  - At the start of each substantive work session, read only
    `../notes/inbox/boop/` and its receipts if present, even from this repo.
    Without the workspace, check local ignored `tmp/notes-inbox/` if present.
    Recursively discover all `**/*.md` files within that inbox, not just
    THOUGHTS.md; do not follow links/symlinks outside it.
  - Automatically organize unreceipted entries into existing records or new
    Proposed stories; additions to existing stories remain proposed without
    changing their status, priority or approval. Route durable goals/context
    to existing intent or processed notes. Preserve uncertainty; ask only
    when project or meaning cannot be classified safely.
  - Never rewrite or delete raw notes. After saving a destination, append a
    source-specific link receipt in the same raw file. Honor existing cross-file
    THOUGHTS receipts and check existing records to avoid duplicates;
    no unprocessed entries means no extra edits.
  - Notes alone never authorize implementation or priority/approval changes.
  - One writer allocates IDs and edits shared indexes; reserve IDs before
    parallel work. Re-read files before writing and preserve other agents' edits.
  - Do not create persistent `handoff.md` files; they duplicate state and go
    stale. Before switching agents/sessions, update the owning story's status,
    outcomes, completed/failing validation and checks not run, remaining work,
    next concrete step and references. If interrupted before a full update,
    append a concise continuation note to that work item before switching;
    do not rely on chat history. Keep durable discoveries in existing docs
    and archived handoff originals unchanged as historical provenance.
- **Keep research durable.** Findings that will matter again go in
  `docs/tracking/research/`, as one living note per topic. Do not write
  redundant notes, dated logs, or scattered `NOTES.md` or `TODO.md` files.
  Keep the docs proportionate to the project.

## AI ignore files

`.aiignore` is the canonical list of paths that AI tools should skip. These
files mirror its patterns:

- `.cursorignore` for Cursor
- `.aiexclude` for Gemini in Android Studio
- `.geminiignore` for Gemini CLI
- the `permissions.deny` `Read(...)` rules in `.claude/settings.json` for
  Claude Code

To change the list, edit `.aiignore` first, then copy the change into each of
the others. For Claude, prefix project-root paths with `/`, as in
`Read(/build/**)`, and add the change to the existing rules without replacing
them.

These files are a convenience, not a security boundary. Not every tool
honours them, and some only honour them in some modes. Never rely on them to
protect secrets; keep secrets out of the workspace.

## Skills

Reusable task playbooks live in `.github/skills/`:

- `performance-investigation`
- `visual-review`
- `platform-release`
- `product-docs`

Load a skill only when the task matches it.
