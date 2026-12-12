---
name: visual-review
description: Inspect boop's rendered UI on a device, emulator, simulator or web build and report visual defects. Use only when the user asks for a visual review, screenshots or a visual check of a change. A passing build or test run is not visual evidence.
---

# Visual review

Visual checks are opt-in. Run this skill only when asked. A successful
`flutter build` or `flutter test` says nothing about how the UI looks, so do
not claim visual correctness without screenshots you actually inspected.

## Scope the review

- Review only the screens and states that the change or the request touches.
  The Phase 1 surfaces are:
  - Splash (`lib/features/splash/`)
  - Nearby (`lib/features/map/`)
  - Boop (`lib/features/scanner/`)
  - Feed (`lib/features/feed/`)
  - Guide (`lib/features/tips/`)
  - the shell header and bottom HUD (`lib/core/shell/`)
  - the lost-signal route
- Cover the states that matter:
  - **Dusk and Warm Paper.** Toggle with the header mode chip or Guide →
    Display.
  - **Transient states.** These include the splash loader and the Boop dry-run
    feedback.
  - **Reduce motion**, when motion changed.
  - **Large text**, when type or layout changed.
- Cover at least one compact and one large phone size. Add web widths only
  when web is in scope.

## Capture

Save captures to the session's files folder, not the repository.

- **Android:**
  - Screenshot: `adb -s <id> exec-out screencap -p > shot.png`
  - Launch: `adb -s <id> shell am start -n club.lowxp.boop/.MainActivity`
  - Transient frames: record with `adb shell screenrecord`, then extract a
    frame with `ffmpeg -ss <t> -i rec.mp4 -frames:v 1 frame.png`.
- **iOS simulator:**
  - Screenshot: `xcrun simctl io <udid> screenshot shot.png`
  - Video: `xcrun simctl io <udid> recordVideo rec.mov`
  - simctl cannot tap, so navigate by hand or from a test.
- **Web:** run `flutter build web --release` and serve `build/web`. If you
  have browser or DevTools tools, use them for widths and screenshots.
- **Check:** confirm dimensions with
  `sips -g pixelWidth -g pixelHeight shot.png`.

## Judge against the system

- Compare against [DESIGN.md](../../../DESIGN.md), which covers palette roles,
  type scale, components and the shell.
- Compare against [PRODUCT.md](../../../PRODUCT.md), which covers the honesty
  rules. A placeholder screen must not show invented live data.
- Look for:
  - contrast in both modes
  - clipping or overflow
  - safe-area and status-bar collisions
  - misaligned pixel art or dither banding
  - tap-target size
  - text truncation
  - state parity between the two modes

## Report

- List each screen and state you inspected, with its screenshot path.
- List the defects found, ordered by severity.
- State plainly which screens, states, sizes or platforms you did **not**
  inspect.
