# Tracking index

This is the navigation hub for boop. work items. The rules live in
[How tracking works](#how-tracking-works) below.

## Open

| ID | Title | Status |
|---|---|---|
| [BOOP-FEAT-0003](stories/BOOP-FEAT-0003-phase-2-backend-auth.md) | Phase 2: Supabase schema, location privacy, RLS and auth | In progress: code done and tested locally, not deployed |
| [BOOP-BUG-0001](stories/BOOP-BUG-0001-ios-simulator-build-xcode-27.md) | `flutter build ios --simulator` fails on Xcode 27 | Proposed, workaround exists |
| [BOOP-FEAT-0002](stories/BOOP-FEAT-0002-persist-theme-mode.md) | Remember the Dusk / Warm Paper choice across launches | Proposed, needs decision |
| [BOOP-UX-0003](stories/BOOP-UX-0003-mascot-art.md) | PS1-style low-poly cat and dog mascot art | Proposed, waiting on art |
| [BOOP-CHORE-0001](stories/BOOP-CHORE-0001-dependency-upgrades.md) | Upgrade flutter_riverpod and go_router when the SDK allows | Blocked on SDK decision |
| [BOOP-SPIKE-0001](stories/BOOP-SPIKE-0001-shared-account-ngo-separation.md) | Shared lowxp.club account and NGO data separation | Proposed, needs ownership decision |

## Epics

| ID | Title | Status |
|---|---|---|
| [BOOP-EPIC-0001](epics/BOOP-EPIC-0001-later-phases.md) | Later phases: real features beyond the Phase 1 shell | Phase 2 in progress; later phases gated |

## Done

| ID | Title |
|---|---|
| [BOOP-FEAT-0001](done/BOOP-FEAT-0001-phase-1-shell.md) | Phase 1: scaffold, design system, splash and HUD shell |
| [BOOP-UX-0002](done/BOOP-UX-0002-mockup-redesign.md) | Redesign Phase 1 UI to follow the earlier interactive mockup |
| [BOOP-UX-0001](done/BOOP-UX-0001-app-icon.md) | Minimal boop. app icon for Android, iOS and Web |
| [BOOP-CHORE-0002](done/BOOP-CHORE-0002-version-control.md) | Git repository and local commit history |

## Research

- [iOS on Xcode 27: simulator builds and the UIScene lifecycle](research/ios-xcode-27.md)
- [Location privacy: 72-hour cutoff, grid fuzzing and what it does not cover](research/location-privacy.md)

## How tracking works

- **One file per story** at `docs/tracking/stories/<ID>-<slug>.md`. When a story is
  done, move it to [done/](done/) and update this index. Epics go in
  [epics/](epics/), and only when they group several stories.
- **IDs are stable:** `BOOP-<TYPE>-<NNNN>`. Each type numbers on its own.
  Supported types and standalone rules are in [WORKFLOW](../WORKFLOW.md);
  historical aliases/paths are in [LEGACY_IDS](LEGACY_IDS.md). Never reuse or
  renumber an ID, even for a deleted or merged story.
- **Next free IDs:** BOOP-BUG-0002, BOOP-FEAT-0004, BOOP-UX-0004, BOOP-PERF-0001, BOOP-EXP-0001,
  BOOP-CHORE-0003, BOOP-EPIC-0002, BOOP-DOCS-0001, BOOP-SPIKE-0002.
  One writer reserves IDs here before parallel work; update this line on allocation.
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
