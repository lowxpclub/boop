import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/backend_config.dart';
import '../domain/auth_session.dart';

/// A sign-in step failed; [message] is safe to show.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  AuthSession get current;

  /// Emits [current] first, then every change.
  Stream<AuthSession> watch();

  /// Emails a one-time code (and a sign-in link) to [email].
  Future<void> sendEmailCode(String email);

  Future<void> verifyEmailCode({required String email, required String code});

  /// Opens Google sign-in. The session arrives later through [watch] once the
  /// browser redirects back to the app.
  Future<void> signInWithGoogle();

  /// Starts an anonymous session for browsing.
  Future<void> continueAsGuest();

  Future<void> signOut();

  Future<CaretakerProfile?> fetchProfile(String userId);
}

/// Mobile builds return to the app through this custom scheme; it must also
/// be listed in the Supabase project's redirect URLs.
const authRedirectUrl = 'club.lowxp.boop://login-callback';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  String get _redirect => kIsWeb ? Uri.base.origin : authRedirectUrl;

  static AuthSession sessionFor(User? user) {
    if (user == null) return const AuthSession.signedOut();
    return AuthSession(
      status: user.isAnonymous ? AuthStatus.guest : AuthStatus.member,
      userId: user.id,
      email: user.email,
    );
  }

  @override
  AuthSession get current => sessionFor(_auth.currentUser);

  @override
  Stream<AuthSession> watch() async* {
    yield current;
    yield* _auth.onAuthStateChange
        .map((state) => sessionFor(state.session?.user))
        .distinct();
  }

  @override
  Future<void> sendEmailCode(String email) => _guard(
    () => _auth.signInWithOtp(email: email.trim(), emailRedirectTo: _redirect),
  );

  @override
  Future<void> verifyEmailCode({required String email, required String code}) =>
      _guard(
        () => _auth.verifyOTP(
          email: email.trim(),
          token: code.trim(),
          type: OtpType.email,
        ),
      );

  @override
  Future<void> signInWithGoogle() => _guard(() async {
    final launched = await _auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: _redirect,
      authScreenLaunchMode: kIsWeb
          ? LaunchMode.platformDefault
          : LaunchMode.externalApplication,
    );
    if (!launched) {
      throw const AuthFailure('Could not open Google sign-in.');
    }
  });

  @override
  Future<void> continueAsGuest() => _guard(_auth.signInAnonymously);

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  @override
  Future<CaretakerProfile?> fetchProfile(String userId) => _guard(() async {
    final row = await _client
        .from('profiles')
        .select('id, handle, display_name, caretaker_verified_at, xp')
        .eq('id', userId)
        .maybeSingle();
    return row == null ? null : CaretakerProfile.fromRow(row);
  });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthFailure {
      rethrow;
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on PostgrestException catch (e) {
      throw AuthFailure(e.message);
    } catch (e) {
      debugPrint('boop. auth error: $e');
      throw const AuthFailure(
        'Could not reach the boop. server. Check your connection and try again.',
      );
    }
  }
}

/// Used when this build has no usable backend. Reads report
/// [AuthStatus.unavailable]; every action fails with [reasons].
class UnconfiguredAuthRepository implements AuthRepository {
  const UnconfiguredAuthRepository(this.reasons);

  final List<String> reasons;

  @override
  AuthSession get current => const AuthSession.unavailable();

  @override
  Stream<AuthSession> watch() => Stream.value(current);

  Never _fail() => throw AuthFailure(
    'Accounts are not set up in this build. ${reasons.join(' ')}',
  );

  @override
  Future<void> sendEmailCode(String email) async => _fail();

  @override
  Future<void> verifyEmailCode({
    required String email,
    required String code,
  }) async => _fail();

  @override
  Future<void> signInWithGoogle() async => _fail();

  @override
  Future<void> continueAsGuest() async => _fail();

  @override
  Future<void> signOut() async {}

  @override
  Future<CaretakerProfile?> fetchProfile(String userId) async => null;
}

/// Why the backend is unavailable in this build; empty when it is ready.
/// Overridden in `main` when Supabase fails to start.
final backendProblemsProvider = Provider<List<String>>(
  (ref) => ref.watch(backendConfigProvider).problems,
);

/// Overridden in `main` with [SupabaseAuthRepository] once Supabase starts.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => UnconfiguredAuthRepository(ref.watch(backendProblemsProvider)),
);

final authSessionProvider = StreamProvider<AuthSession>(
  (ref) => ref.watch(authRepositoryProvider).watch(),
);

/// The member's own profile, or null for guests and signed-out people.
final caretakerProfileProvider = FutureProvider<CaretakerProfile?>((ref) {
  final session = ref.watch(authSessionProvider).value;
  final userId = session?.userId;
  if (session?.status != AuthStatus.member || userId == null) {
    return Future.value();
  }
  return ref.watch(authRepositoryProvider).fetchProfile(userId);
});
