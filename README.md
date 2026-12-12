# boop.

**boop a tag. look out for the pack.** A neighbourhood pet and stray care app by
[lowxp.club](https://lowxp.club), built with Flutter for Android, iOS and a
lightweight web build (app id `club.lowxp.boop`).

## Status: Phase 1 (shell only)

Phase 1 ships the project scaffold, the lowxp.club design system, the retro
splash and the four-tab HUD shell. Scanning, maps, the feed, sign-in and the
backend arrive in later phases. Every tab says so on screen, and none of them
shows invented live data.

| Surface | What works now |
|---|---|
| Start screen | Dithered dusk sky with pixel stars, `boop.` wordmark, dog and cat duo, `LV 01` loader, **TAP TO ENTER**; enters on its own about 1.2 s after loading |
| Nearby | Illustrated block tagged `PREVIEW · NOT LIVE` and an empty pack card |
| Boop (centre key) | SCAN TAG / TAG STUDIO toggle, viewfinder placeholder, `BOOP A TAG` (a dry run that logs nothing), manual code marked SOON |
| Feed | ALL / DOGS / CATS / SOS filters over an empty feed |
| Guide | Guest caretaker card (LV 01, 0 XP, 0-day streak), the Dusk / Warm Paper switch and the field guide outline |

The theme switch (the mode chip in the header, or the Studio theme card on Guide)
is in memory only and resets to Dusk on relaunch.

## Toolchain

| Tool | Version |
|---|---|
| Flutter | 3.38.7 (stable) |
| Dart | 3.10.7 |
| flutter_riverpod | 3.3.2 |
| go_router | 17.5.0 |
| flutter_lints | 6.0.0 |

flutter_riverpod 3.5.0 and go_router 18.2.0 need Dart ^3.12 and are not
compatible with this SDK. Minimums are iOS 15 and the Flutter default Android
minSdk.

## Commands

```sh
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d <device-id>          # e.g. emulator-5554 or a simulator UDID
flutter build web --release         # output: build/web
```

## Layout

```
lib/
  main.dart                 entry point (ProviderScope + BoopApp)
  core/                     app, router (GoRouter), HUD shell
  theme/                    palette, typography, ThemeData, mode controller
  widgets/lowxp/            reusable lowxp.club components
  features/
    splash/ map/ scanner/ feed/ tips/   Phase 1 screens
    auth/ animals/ community/ sos/      reserved for later phases
assets/fonts/               Fredoka and JetBrains Mono (OFL)
tool/                       generate_app_icons.py (launcher and web icons)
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
- **iOS on Xcode 27:** `flutter build ios --simulator` fails with
  `Flutter.framework ... does not contain architectures "arm64 x86_64"`.
  Xcode 27's `lipo -verify_arch` rejects more than one architecture, which
  breaks the universal-simulator thinning in Flutter 3.38.7. Run
  `flutter run -d <simulator-udid>` instead; it builds only the active
  architecture.
- **App icon:** a minimal `b.` mark on deep plum for Android (adaptive, with
  a themed-icon layer), iOS and web. Regenerate it with
  `python3 tool/generate_app_icons.py` (needs Pillow).
- **Haptics:** these do nothing on the web.
