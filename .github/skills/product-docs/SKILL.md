---
name: product-docs
description: Write or update boop's user-facing and product documentation (README.md, PRODUCT.md, DESIGN.md) so it matches the app's real behaviour. Use when a change affects what users see or do, or when the docs are asked for or found stale.
---

# Product docs

Docs describe what the app **does today**. Ideas, plans and later phases must
be labelled as such, never written as if they were current behaviour.

## Which file owns what

- [README.md](../../../README.md) covers:
  - phase status and what each tab currently shows
  - toolchain and commands
  - layout and platform notes
- [PRODUCT.md](../../../PRODUCT.md) covers:
  - what boop. is and who uses it
  - voice and brand commitments
  - honesty rules and phases
  - marked *(assumed)* items stay marked until the user confirms them
- [DESIGN.md](../../../DESIGN.md) covers the design system: colour roles, type,
  components, shell, motion, haptics and accessibility.
- `lib/features/<f>/README.md` placeholders mark reserved features.
- [docs/product/](../../../docs/product/README.md) holds longer
  current-behaviour pages, if any are needed. Plans and open decisions
  belong in [docs/tracking/](../../../docs/tracking/INDEX.md), never in the
  user docs.

Keep each fact in one place and link to it from elsewhere. Agent-only guidance
belongs in AGENTS.md, not in user docs.

## Workflow

1. **Verify against code.** Before stating any behaviour, find it with `rg`
   in `lib/`. That covers copy strings, routes in
   `lib/core/router/routes.dart` and palette values in
   `lib/theme/lowxp_palette.dart`. If the code and the doc disagree, the code
   is the truth; fix the doc, or flag the gap if the code looks wrong.
2. **Separate the present from the future.** Use explicit wording: "Phase 1
   shows …" versus "planned (later phase): …". Never describe placeholder
   surfaces as working features, and never quote invented live data.
3. **Keep copy consistent.**
   - Product microcopy uses the app's voice: "boop", "the pack", uppercase HUD
     labels and the lowercase **boop.** wordmark.
   - Exact strings shown in the UI must match the code character for
     character.
4. **Update everything affected in the same change.** That includes status
   tables, tab descriptions, platform notes and the AGENTS.md known issues.
5. **Report.** List which docs you changed, and any statements you could not
   verify against code or a running build.
