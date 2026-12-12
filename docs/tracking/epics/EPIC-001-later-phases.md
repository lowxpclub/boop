# EPIC-001: Later phases, real features beyond the Phase 1 shell

**Status:** Phase 2 is in progress; the user said "Proceed to Phase 2".
Phase 3 and later stay gated until the user explicitly asks for them.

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
  [docs/intent/THOUGHTS.md](../../intent/THOUGHTS.md) or as a research note,
  so it can be split into stories here?

## Stories

- [FEAT-003](../FEAT-003-phase-2-backend-auth.md): Phase 2, covering the
  Supabase schema, location privacy, RLS and auth. The backend is now
  Supabase.

Create stories for later phases only when their scope is known.
