# BOOP-UX-0001: Minimal boop. app icon for Android, iOS and Web

**Legacy ID:** `UX-001` (same story; not a new allocation).

**Status:** Done. Shipped with [BOOP-UX-0002](BOOP-UX-0002-mockup-redesign.md).

## Context

- Phase 1 shipped with the default Flutter launcher icons. The native launch
  screens and the web manifest already use the Deep Plum canvas `#23192D`.
- The user then asked to "also create a minimal app icon for it".

## Acceptance criteria

- The icon is minimal, legible at small sizes, and consistent with the
  **boop.** brand.
- It is integrated for Android (`mipmap-*`), iOS (`AppIcon.appiconset`) and
  Web (`web/icons/`, `web/favicon.png`).

## Decisions

- The icon is a lowercase Fredoka Bold `b.`: a cream `b` with a rose period
  on deep plum, a dithered dusk horizon and one pixel star. See the App icon
  section of [DESIGN.md](../../../DESIGN.md).
- **Android:** an adaptive icon (`mipmap-anydpi-v26`) with background,
  foreground and monochrome layers, plus a rounded legacy `ic_launcher.png`.
- **iOS:** opaque PNGs in `AppIcon.appiconset`.
- **Web:** `web/icons/` (including the maskable icons) and a 32px
  `favicon.png`.
- `tool/generate_app_icons.py` regenerates every size. It needs Pillow.

## Verification

- Sizes and alpha were checked with `sips`.
- Mask previews (circle, squircle, themed and maskable) were inspected as
  images.
- The icon has not yet been seen on a real launcher or home screen.

## Open questions

- The icon is designed in-session, not by a designer. Does the user want to
  replace it with final art later?
