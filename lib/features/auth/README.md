# auth

Accounts, added in Phase 2 ([BOOP-FEAT-0003](../../../docs/tracking/stories/BOOP-FEAT-0003-phase-2-backend-auth.md)).

- `domain/auth_session.dart` has `AuthSession` (unavailable, signedOut,
  guest or member) and `CaretakerProfile` (the caller's own `profiles` row).
- `data/auth_repository.dart` has the `AuthRepository` interface:
  - `SupabaseAuthRepository` handles the email code, Google OAuth and
    anonymous guest sign-ins.
  - `UnconfiguredAuthRepository` is used when the build has no backend
    config.
  - The file also defines the Riverpod providers.
- `presentation/sign_in_screen.dart` is the `/sign-in` route, opened from
  the Guide tab's account card.

`lib/main.dart` swaps in the Supabase repository only when
`BackendConfig.fromEnvironment()` is valid and `Supabase.initialize`
succeeds. Tests override `authRepositoryProvider` with a fake; see
`test/auth_flow_test.dart`.
