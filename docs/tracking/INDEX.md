# Tracking index

This is the navigation hub for boop. work items. The rules live in
[How tracking works](#how-tracking-works) below.

## Open

| ID | Title | Status |
|---|---|---|
| [FEAT-003](FEAT-003-phase-2-backend-auth.md) | Phase 2: Supabase schema, location privacy, RLS and auth | In progress: code done and tested locally, not deployed |
| [BUG-001](BUG-001-ios-simulator-build-xcode-27.md) | `flutter build ios --simulator` fails on Xcode 27 | Open, workaround exists |
| [FEAT-002](FEAT-002-persist-theme-mode.md) | Remember the Dusk / Warm Paper choice across launches | Proposed, needs decision |
| [UX-003](UX-003-mascot-art.md) | PS1-style low-poly cat and dog mascot art | Proposed, waiting on art |
| [CHORE-001](CHORE-001-dependency-upgrades.md) | Upgrade flutter_riverpod and go_router when the SDK allows | Blocked on SDK decision |
| [CHORE-002](CHORE-002-version-control.md) | Put the project under git version control | Partly done: repo exists, no commits |

## Epics

| ID | Title | Status |
|---|---|---|
| [EPIC-001](epics/EPIC-001-later-phases.md) | Later phases: real features beyond the Phase 1 shell | Phase 2 in progress; later phases gated |

## Done

| ID | Title |
|---|---|
| [FEAT-001](done/FEAT-001-phase-1-shell.md) | Phase 1: scaffold, design system, splash and HUD shell |
| [UX-002](done/UX-002-mockup-redesign.md) | Redesign Phase 1 UI to follow the earlier interactive mockup |
| [UX-001](done/UX-001-app-icon.md) | Minimal boop. app icon for Android, iOS and Web |

## Research

- [iOS on Xcode 27: simulator builds and the UIScene lifecycle](research/ios-xcode-27.md)
- [Location privacy: 72-hour cutoff, grid fuzzing and what it does not cover](research/location-privacy.md)

## How tracking works

- **One file per story** at `docs/tracking/<ID>-<slug>.md`. When a story is
  done, move it to [done/](done/) and update this index. Epics go in
  [epics/](epics/), and only when they group several stories.
- **IDs are stable.** Each prefix numbers on its own: `BUG`, `FEAT`, `UX`,
  `PERF`, `EXP` and `CHORE` for stories, `EPIC` for epics. Never reuse or
  renumber an ID, even for a deleted or merged story.
- **Next free IDs:** BUG-002, FEAT-004, UX-004, PERF-001, EXP-001,
  CHORE-003, EPIC-002. Update this line whenever you allocate an ID.
- **Status values:**
    - Proposed: an idea, not approved to build.
    - Approved: the user asked for it.
    - In progress.
    - Blocked: say on what.
    - Done.
    - Dropped: kept for history.
- **Story sections**, used only when they have content:
    - **Context:** the source, quoted where possible.
    - **Decisions:** what is settled, and who decided it.
    - **Acceptance criteria:** only criteria that are actually known.
    - **Open questions.**
    - **Remaining work.**
- **Links.** Use relative Markdown links so the folder works in Obsidian.
- **Research.** Durable findings that more than one story relies on go in
  [research/](research/). Update the existing note instead of adding dated
  copies.
