# CHORE-002: Put the project under git version control

**Status:** Partly done. The folder is now a git repository on branch
`main`, but it has no commits yet. Agents do not commit or push unless asked.

## Context

At first the project folder was not a git repository. Before the first
commit:

- changes have no history
- `git diff --check` checks nothing (see [AGENTS.md](../../AGENTS.md))
- `.gitignore` already keeps ignored files out of `git add`, including
  `env/*.json` (Supabase keys). Check with `git check-ignore -v <path>`.

## Open questions

- When should the first commit happen? Which remote, if any?
- Should the agent guidance and docs be committed together with the Phase 1
  code?
