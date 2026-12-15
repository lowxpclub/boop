# BOOP-CHORE-0002: Put the project under git version control

**Legacy ID:** `CHORE-002` (same story; not a new allocation).

**Status:** Done. The folder is a Git repository with local commit history.
Agents do not commit or push unless asked.

## Context

At first the project folder was not a Git repository. That limitation is now
historical. `.gitignore` keeps ignored files out of `git add`, including
`env/*.json` (Supabase keys). Check with `git check-ignore -v <path>`.

## Outcome and evidence

During the documentation migration, local HEAD was verified as
`71692beaff8b1847ae6e918964ecb507963d3971` (Phase 2), preceded by the Phase 1
commit. This resolves the original no-history task, not verification of a fresh
remote push. Documentation changes were uncommitted at the time of that check.
