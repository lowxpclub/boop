# CHORE-002: Put the project under git version control

**Status:** Proposed, needs a decision. Not approved to build.

## Context

The project folder is not a git repository. Without one:

- changes have no history
- `git diff --check` is unavailable (see [AGENTS.md](../../AGENTS.md))
- the existing `.gitignore` files do nothing

## Open questions

- Should the folder become a git repository? If so, which remote, if any?
- Should the agent guidance and docs be committed together with the Phase 1
  code?
