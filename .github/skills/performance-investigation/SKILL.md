---
name: performance-investigation
description: Investigate and fix jank, slow startup, high CPU/GPU, memory growth or battery drain in boop. Use when a task reports or targets a performance problem. Requires before/after measurement on a representative platform.
---

# Performance investigation

Measure first, change second, measure again. A fix you have not measured is a
hypothesis. Report it that way.

## 1. Pin the symptom

- Record what is slow, where, and on which platform: Android, iOS or Web.
- Decide which metric shows it:
  - frame build and raster times
  - time to first frame
  - CPU or GPU load
  - memory over time
- Choose a representative target:
  - a profile build on a physical device or emulator
  - never a debug build for timing (debug mode is JIT and unoptimised)
  - never a widget test

## 2. Measure the baseline

- Profile run: `flutter run --profile -d <device-id>`. Profile builds do not
  run on iOS simulators, so use a device or Android.
- Open Flutter DevTools from the URL the run prints. Use the Performance view
  for frames and the CPU profiler for hot paths. If you have Chrome DevTools
  MCP tools, they can drive the Web build.
- Android frame stats: `adb -s <id> shell dumpsys gfxinfo club.lowxp.boop`.
  Reset first with `... gfxinfo club.lowxp.boop reset`.
- Startup: `flutter run --profile --trace-startup -d <device-id>` writes
  `build/start_up_info.json`.
- Record the conditions with every number:
  - device or emulator model
  - OS version
  - build mode
  - theme mode (Dusk or Warm Paper)
  - reduce-motion state
  - which tab or screen
  - how long you measured

## 3. Likely hotspots in this codebase

- **`lib/widgets/lowxp/dither_gradient_background.dart`:** the dithered sky
  and grain painter (`_SkyPainter`) and the animated `PixelStarField`.
  - Check `shouldRepaint`.
  - Check that the expensive sky stays cached or isolated behind a
    `RepaintBoundary` while the stars animate.
- **Repeating animations:** the star twinkle, the Boop pulse
  (`lib/features/scanner/presentation/boop_screen.dart`) and the blinking
  cursor (`lowxp_signatures.dart`). They must stop offscreen. `_Branch` in
  `lib/core/shell/hud_shell.dart` uses `TickerMode` for this.
- **`HudTexturePainter` and the dashed or segment painters**, which are drawn
  per card.

## 4. Change and re-measure

- Make one focused change at a time and repeat the identical measurement.
- Add a regression test when the property is testable, for example "ticker
  disabled when tab inactive" or "painter does not repaint for an unchanged
  config".
- Keep visual output identical unless the user agreed to change it.

## 5. Report

Include:

- before and after numbers, with their conditions
- what changed
- which platforms or screens you did **not** measure

Do not generalise an emulator or desktop result to all devices.
