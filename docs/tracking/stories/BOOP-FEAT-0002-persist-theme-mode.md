# BOOP-FEAT-0002: Remember the Dusk / Warm Paper choice across launches

**Legacy ID:** `FEAT-002` (same story; not a new allocation).

**Status:** Proposed, needs a decision. Not approved to build.

## Context

The theme switch (the header mode chip, or Guide → Display) only holds the
choice in memory (`lowxpModeProvider`), so the app resets to Dusk on every
launch. This is an observation from Phase 1, not a user request. The brief
says only that Dusk is the default and Warm Paper is a toggle.

## Open questions

- Should the choice persist?
- Should there be a "follow system light/dark" option?
- Persisting would need a storage dependency, such as `shared_preferences`.
  Adding a package needs approval.
