# BOOP-EPIC-0001: Later phases, real features beyond the Phase 1 shell

**Legacy ID:** `EPIC-001` (same story; not a new allocation).

**Status:** Phase 2 is in progress; the user said "Proceed to Phase 2".
Phase 3 and later stay gated until the user explicitly asks for them.
Work on one phase at a time. At a phase handoff, provide the applicable
commands and verification checklist, then await explicit approval for the next.

## Context

These feature areas come from [PRODUCT.md](../../../PRODUCT.md) and the
reserved folders in `lib/features/`:

- **Scanner:** "boop" a tag to log a sighting or feeding. The `ready` haptic
  is reserved for a confirmed scan.
- **Map:** see who is nearby.
- **Feed:** follow the pack.
- **Auth:** accounts.
- **Animals:** pet and stray profiles.
- **Community.**
- **SOS:** raise an SOS.
- **Tips:** care basics.
- **Caretaker XP and shared care streaks**, shown with `PixelProgressBar`.

## Open questions

- The full multi-phase brief (which phase delivers which feature, and the
  backend choice) is not recorded in this repository. Should it be added to
  a source-linked intent/research note,
  so it can be split into stories here?

## Stories

- [BOOP-FEAT-0003](../stories/BOOP-FEAT-0003-phase-2-backend-auth.md): Phase 2, covering the
  Supabase schema, location privacy, RLS and auth. The backend is now
  Supabase.

Create stories for later phases only when their scope is known.

The archived handoff described QR scanning, tag registration, deep-link
profiles, printable tags and a web profile as possible Phase 3 scope.
The full source brief is still missing; preserve this as unconfirmed context,
not a new approved phase or acceptance criteria.
