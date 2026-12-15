# BOOP-CHORE-0001: Upgrade flutter_riverpod and go_router when the SDK allows

**Legacy ID:** `CHORE-001` (same story; not a new allocation).

**Status:** Blocked on a decision about the shared Flutter SDK.

## Context

The project pins flutter_riverpod 3.3.2 and go_router 17.5.0. At Phase 1
time, the latest releases were flutter_riverpod 3.5.0 and go_router 18.2.0.
Both require Dart ^3.12 (Flutter 3.50.x), and the user's shared SDK is
Flutter 3.38.7 with Dart 3.10.7.

## Decisions

- Do not upgrade the user's shared SDK without the user's say.

## Remaining work

- Once the SDK moves, bump both packages and check their migration notes
  (go_router 18 is a major version).
- Then run analyze and test, and update the toolchain tables in
  [README.md](../../../README.md) and [AGENTS.md](../../../AGENTS.md).
