# BOOP-UX-0002: Redesign Phase 1 UI to follow the earlier interactive mockup

**Legacy ID:** `UX-002` (same story; not a new allocation).

**Status:** Done.

## Context

The user said:

> i don't like the design at all, especially the fonts used. added a
> reference for an earlier mockup build, i liked most of the stuff from
> there including the splashscreen/start screen.

The reference is an HTML interactive mockup the user supplied in the session
(`boop_by_lowxp_club_interactive_mockup.html`). It is not stored in this
repository.

## Decisions

- **Typography, splash and visual treatment** should closely follow the
  mockup.
- **Scope stays Phase 1.** Functional behaviour is preserved. There is no
  scanner or backend work, and no fake data.

## Acceptance criteria

- The app's typography, splash or start screen and visual treatment closely
  follow the reference mockup.
- Existing Phase 1 behaviour is preserved and still covered by tests:
  - splash to shell
  - four tabs
  - Dusk and Warm Paper
  - haptics
  - the honest placeholders
- [DESIGN.md](../../../DESIGN.md) and [README.md](../../../README.md) describe the
  resulting UI.

## Outcome

- **Fonts:** Fredoka (wordmark and titles) and JetBrains Mono (UI) replace
  VT323.
- **Visual treatment:** the mockup palette tokens, rounded tactile buttons
  with a 4px offset and cozy grain.
- **Start screen:** rebuilt to the mockup, ending in `TAP TO ENTER`.
- **Shell:** a compact four-tab bar with a raised rose BOOP key.
- **Screens:** Nearby, Boop, Feed and Guide follow the mockup's structure
  with honest empty states.
- Deviations are listed in [DESIGN.md](../../../DESIGN.md#deviations-from-the-mockup).
- **Tests:** existing behaviour remains covered, and a new test checks the
  layout on a 320×568 phone in both themes.
- **Not yet verified:** visual results on devices. No screenshots or
  platform builds were requested for this change.

## Open questions

- "Most of the stuff" means some parts of the mockup are not wanted. Which
  parts? If not specified, follow the mockup and list any deviations at
  handoff.
- Should the mockup HTML be copied into the repository (for example under
  `docs/intent/`) as a lasting design reference?
