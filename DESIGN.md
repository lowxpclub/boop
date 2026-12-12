# boop. design system

This is the lowxp.club look for boop., rebuilt to follow the user's earlier
interactive HTML mockup. The mood is a cozy dusk-sky indie HUD: rounded
Fredoka wordmarks, JetBrains Mono telemetry, tactile buttons with hard 4px
offset shadows, an ordered-dither sunset on the start screen and one pink
period. It sits alongside its sibling apps *orikiri* and *pastel chalk*.

Code lives in `lib/theme/` (tokens) and `lib/widgets/lowxp/` (components;
import `package:boop/widgets/lowxp/lowxp.dart`).

## Principles

1. **Cozy, not crunchy.** Corners are soft (8 to 16px radius), type is
   rounded, and the pixel charm is concentrated in a few places: the dither
   sky, the pixel stars, the segmented LV bar and the period.
2. **Tactile means a hard shadow.** Buttons sit on a solid 4px offset shadow
   and press down onto it. There is no soft drop shadow on controls, no
   glassy blur and no gradient text.
3. **Pink is a signal.** Pastel rose marks the wordmark and title period, the
   cursor, active tabs and chips, filled progress and the BOOP key.
4. **Honest HUD.** Empty states say what is missing and which phase fills it.
   Counters start at zero. Illustrations that look like data (the map) are
   tagged `PREVIEW · NOT LIVE`.

## Colour

Read colours through `LowxpPalette.of(context)`, never as raw swatches. The
main semantic roles:

| Role | Dusk (default) | Warm Paper |
|---|---|---|
| canvas | `#23192D` deep plum | `#EFE6D8` kraft paper |
| card | `#2E213B` elevated plum | `#FAF5EC` off-white |
| cardAlt (chips, ghost buttons) | `#362745` | `#F3EAD9` |
| nav (bottom HUD) | `#1D1426` | `#E7DCCB` |
| text | `#E8DFEE` soft lavender | `#2D2036` plum ink |
| muted | `#9B8BA8` muted mist | `#66576F` |
| highlight (titles) | `#F7EFE5` warm cream | `#2D2036` |
| accent (fills, period) | `#F28DA8` pastel rose | `#D97A92` |
| accentText (small pink text) | `#F28DA8` | `#8A4257` |
| peach (kana, secondary) | `#E69F93` sunset peach | `#DF9A9A` dusty rose |
| safe / fed | `#8AD6B5` mint | `#276B50` |
| caution | `#F2C57C` amber | `#8A5A12` |
| sos | `#E86A7A` coral | `#B23A4E` |

Notes:

- Paper `muted` and `accentText` are deeper than the mockup's `#7A6B82` and
  `#D97A92`. The mockup values fall below 4.5:1 for small text on kraft
  paper, so they are kept only for fills.
- The paper safe, caution and SOS colours are darkened variants of the Dusk
  hues so that labels stay legible on a light background.
- The native launch colour `#23192D` is duplicated in
  `android/app/src/main/res/values/colors.xml`,
  `ios/Runner/Base.lproj/LaunchScreen.storyboard` and `web/`. Keep them in
  sync with `LowxpSwatch.deepPlum`.

## Type

| Style | Font | Size / tracking | Use |
|---|---|---|---|
| `wordmark` | Fredoka 700 | 72 / -1.8 | `boop.` on the start screen (scales 64 to 96 with width) |
| `title` | Fredoka 700 | 30 / -0.4 | screen titles ("the block, mapped.") |
| `heading` | Fredoka 600 | 20 | card headings and empty-state lines |
| `body` | JetBrains Mono | 13, line height 1.55 | descriptions |
| `hud` | JetBrains Mono 700 | 10 / 1.2, UPPERCASE | tags, nav labels, loader text |
| `eyebrow` | JetBrains Mono 700 | 10 / 1.8, UPPERCASE | `— NEARBY PACK` in accentText |
| `signature` | JetBrains Mono | 12 / 1.2 | `by lowxp.club`, the tagline |
| `button` | JetBrains Mono 700 | 13 / 0.52, UPPERCASE | button labels |

Wordmarks and titles are lowercase and end in a pink period (`BoopWordmark`,
`LowxpTitle`). Fredoka is a variable font, so bold styles also set
`FontVariation('wght', …)`. Both fonts are bundled under the OFL licence in
`assets/fonts/`.

## Components

| Component | What it is |
|---|---|
| `DitherGradientBackground` | The start-screen sky. It rasterises a 4×4 Bayer ordered dither from deep plum through dusky rose `#844A60` to sunset peach, adds faint deterministic grain, and draws it with nearest-neighbour scaling. Cream and rose 4-point pixel stars sit at the mockup's grid positions. |
| `OffsetTactileButton` | Three variants: `primary` (cream face, ink border, rose shadow), `rose` (rose face, peach shadow, used for BOOP actions) and `ghost` (quiet secondary). A solid 4px offset shadow; the face drops onto it on press with a `press` haptic. Optional `→` arrow. Minimum target 44px. |
| `HudCard` | A 14px-radius card with a 1px line border, an uppercase mono header with a `HudTag` status (`EMPTY`, `SOON`), and a `DashedDivider`. |
| `PixelProgressBar` | A segmented RPG bar in a rounded track, 10 segments by default, with an optional `LV 01` (`LevelText`) and label header. Used for the loader, caretaker XP and care streaks. |
| `PetPortrait` / `MascotSlot` | Vector portraits of the mockup's dog and cat, drawn with CustomPainter. `MascotSlot` frames them as placeholders for future PS1-style art. |
| Signatures | `BoopWordmark`, `LowxpTitle`, `EyebrowLabel`, `BlinkingCursor`, `VerticalKana` (ようこそ, みまもり), `PixelSparkle`, `StudioSignature` (`by lowxp.club`), `GrainOverlay`, `showLowxpToast`. |

## Start screen

The splash always renders in Dusk, whatever the app theme. Top to bottom:

- `by lowxp.club`, with vertical `ようこそ` kana on the right
- `— WELCOME TO THE PACK —`
- the `boop.` wordmark with a soft glow
- the tagline `boop a tag. look out for the pack.` with a blinking cursor
- a translucent duo badge: dog and cat, `INDIE STRAY TRACKER`,
  `QR TAGS • SHARED CARE`
- the `LV 01` loader, which steps `SNIFFING AREA...` → `LOADING PACK...` →
  `READY TO BOOP`
- a full-width `TAP TO ENTER →` button

Tapping anywhere enters. After the loader completes, the screen waits 1.2s
and then enters on its own. The exit fades and scales slightly.

## Shell

- `HudHeader`: the `boop.` wordmark and the `DUSK` / `PAPER` mode chip.
- `BottomHud`, with tabs in this order:
  1. MAP
  2. **BOOP**: a raised rose key in the centre
  3. FEED
  4. GUIDE

  The active tab shows a rose-tinted pill.
- A faint 4px grain sits over the whole shell.
- Tab bodies cross-fade over 260ms. Inactive branches are muted with
  `TickerMode` inside the fade, so their own animations pause but the fade-out
  still runs. A regression test covers this.
- **Full-screen routes** sit outside the bottom HUD and fade in. The only one
  today is `/sign-in`.
  - They reuse `HudPage` with `onBack`, which adds a BACK chip (48dp target,
    tick haptic).
  - Each error appears as an SOS-tinted note inside the card whose action
    failed, and is announced as a live region.
- **Account status tags** on the Guide card: `OFFLINE` (caution),
  `NOT SIGNED IN`, `GUEST`, `UNVERIFIED` (caution) and `VERIFIED` (safe).

## App icon

The icon is a lowercase Fredoka Bold `b.`: a cream `b` with a rose period on
deep plum, a dithered dusk horizon along the bottom edge and one cream pixel
star.

- **Android:** an adaptive icon in `mipmap-anydpi-v26` with background,
  foreground and monochrome (themed icon) layers, plus a rounded legacy
  `ic_launcher.png`.
- **iOS:** an opaque, full-bleed `AppIcon.appiconset`.
- **Web:** `web/icons/` (including maskable variants) and a 32px
  `favicon.png`.

`python3 tool/generate_app_icons.py` regenerates every size from the bundled
font. It needs Pillow.

## Motion and haptics

`LowxpMotion` provides `fast` (110ms), `medium` (260ms) and `slow` (620ms)
durations, with an expo-out curve. Every duration passes through
`LowxpMotion.of(context, …)` and collapses to zero when the OS reduce-motion
setting is on.

Under reduce-motion:

- the start-screen stagger is skipped
- the scanner laser parks mid-frame
- cursors stay solid

`LowxpHaptics` defines four haptics:

| Haptic | Flutter call | Used for |
|---|---|---|
| `tick` | selectionClick | tab change, segmented toggles, filter chips, start-screen skip |
| `press` | lightImpact | tactile buttons, mode chip, loader complete |
| `boop` | mediumImpact | BOOP A TAG |
| `ready` | heavyImpact | reserved for a confirmed scan in a later phase |

Haptics do nothing on the web.

## Accessibility

- Text contrast is at least 4.5:1 in both modes.
- Tab targets carry semantic labels ("Nearby map", "Boop, scan a tag", "Pack
  feed", "Guide and profile").
- Decorative portraits, stars, grain and kana are excluded from semantics.
- Layouts are tested down to a 320×568 phone in both themes.

## Deviations from the mockup

- **Duo badge copy:** it reads `QR TAGS • SHARED CARE` instead of
  `QR TAGS • 72H PRIVACY • CARE`, because no privacy feature exists yet.
- **No sample data:** the mockup's sample animals, counters and demo scan
  buttons are left out. Their places hold honest empty states.
- **Icons:** Material icons stand in for the mockup's Heroicons.
- **Contrast:** the Warm Paper text tokens are deeper than the mockup's (see
  Colour above).
