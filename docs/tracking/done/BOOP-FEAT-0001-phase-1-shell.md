# BOOP-FEAT-0001: Phase 1 scaffold, design system, splash and HUD shell

**Legacy ID:** `FEAT-001` (same story; not a new allocation).

**Status:** Done. Handed off to the coordinator after validation.

## Context

The user's Phase 1 brief:

> Initialize Flutter project (club.lowxp.boop), Riverpod, GoRouter, and
> folder structure. Build the lowxp.club theme (Dusk + Warm Paper),
> typography, DitherGradientBackground, OffsetTactileButton, HudCard, and
> PixelProgressBar. Create the retro boop. splash screen (dither gradient,
> pixel stars, LV 01 loader, by lowxp.club, "TAP TO SKIP") leading into the
> 4-tab bottom HUD navigation shell: Nearby Map, Boop (Center Scan Action),
> Feed, and Guide/Profile. Verify: Run app on emulator/device, inspect
> theme, animations, haptics, and navigation.

Later, the user asked for Phase 1 to be rebuilt from scratch rather than
reusing an earlier attempt.

## Decisions

- **Packages.** flutter_riverpod 3.3.2 and go_router 17.5.0 are the newest
  versions compatible with the user's shared Flutter 3.38.7 SDK. The SDK is
  not upgraded; see [BOOP-CHORE-0001](../stories/BOOP-CHORE-0001-dependency-upgrades.md).
- **Honesty.** Placeholder tabs say plainly that features arrive later, and
  show no invented live data. See [PRODUCT.md](../../../PRODUCT.md).
- **Paper accent colour.** Warm Paper uses a darker accent for text
  (`#9C4F63`), because Dusty Rose `#DF9A9A` on paper is only about 2:1
  contrast. See [DESIGN.md](../../../DESIGN.md).
- **Theme state.** The theme choice is held in memory only. Persisting it is
  [BOOP-FEAT-0002](../stories/BOOP-FEAT-0002-persist-theme-mode.md).

## Verification at handoff

- `flutter analyze` reported no issues, and `flutter test` passed 14 tests.
- `flutter build web --release` succeeded.
- The Android emulator showed the splash and all four tabs in Dusk and Warm
  Paper.
- The iOS 27.2 simulator showed the splash and Nearby via `flutter run`. The
  iOS build needed the UIScene migration; see
  [research/ios-xcode-27.md](../research/ios-xcode-27.md) and
  [BOOP-BUG-0001](../stories/BOOP-BUG-0001-ios-simulator-build-xcode-27.md).

## Follow-ups

- [BOOP-UX-0001](BOOP-UX-0001-app-icon.md): launcher icons were still the Flutter
  defaults.
- [BOOP-UX-0002](BOOP-UX-0002-mockup-redesign.md): the user later rejected the visual
  design.
