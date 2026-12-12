# CLAUDE.md

Follow [AGENTS.md](AGENTS.md). It is the shared source of truth for this
repository: overview, toolchain, module map, conventions, commands and known
issues. Reusable task skills live in [.github/skills/](.github/skills/).

Claude-specific: `.claude/settings.json` holds the `Read` deny rules that
mirror `.aiignore`. Add new rules without removing the existing ones.
