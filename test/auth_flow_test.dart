import 'dart:async';

import 'package:boop/core/app.dart';
import 'package:boop/core/router/app_router.dart';
import 'package:boop/core/router/routes.dart';
import 'package:boop/features/auth/data/auth_repository.dart';
import 'package:boop/features/auth/domain/auth_session.dart';
import 'package:boop/features/auth/presentation/sign_in_screen.dart';
import 'package:boop/features/splash/presentation/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory stand-in for Supabase Auth.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.profile});

  final CaretakerProfile? profile;
  final _changes = StreamController<AuthSession>.broadcast();
  final calls = <String>[];
  AuthSession _current = const AuthSession.signedOut();

  void _emit(AuthSession next) {
    _current = next;
    _changes.add(next);
  }

  @override
  AuthSession get current => _current;

  @override
  Stream<AuthSession> watch() async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<void> sendEmailCode(String email) async => calls.add('send $email');

  @override
  Future<void> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    calls.add('verify $email $code');
    if (code != '123456') throw const AuthFailure('That code did not work.');
    _emit(AuthSession(status: AuthStatus.member, userId: 'u1', email: email));
  }

  @override
  Future<void> signInWithGoogle() async => calls.add('google');

  @override
  Future<void> continueAsGuest() async {
    calls.add('guest');
    _emit(const AuthSession(status: AuthStatus.guest, userId: 'g1'));
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _emit(const AuthSession.signedOut());
  }

  @override
  Future<CaretakerProfile?> fetchProfile(String userId) async => profile;
}

Future<ProviderContainer> _bootToGuide(
  WidgetTester tester,
  List<Override> overrides,
) async {
  tester.view
    ..physicalSize = const Size(1179, 2556)
    ..devicePixelRatio = 3;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async => null,
  );

  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const BoopApp()),
  );
  await tester.pump();
  await tester.tap(find.byType(SplashScreen));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel('Guide and profile'));
  await tester.pumpAndSettle();
  return container;
}

String _path(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

Finder _label(String text) => find.text(text, findRichText: true);

Future<void> _tapButton(WidgetTester tester, String label) async {
  final target = _label(label);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a build without a backend explains setup and disables sign-in', (
    tester,
  ) async {
    await _bootToGuide(tester, [
      backendProblemsProvider.overrideWithValue(['SUPABASE_URL is not set.']),
    ]);
    expect(_label('OFFLINE'), findsOneWidget);

    await _tapButton(tester, 'SIGN IN');
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.textContaining('SUPABASE_URL is not set.'), findsWidgets);

    final sendCode = _label('SEND CODE');
    await tester.ensureVisible(sendCode);
    await tester.tap(sendCode, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(_label('VERIFY CODE'), findsNothing);
  });

  testWidgets('email code sign-in returns to Guide as an unverified member', (
    tester,
  ) async {
    final repo = FakeAuthRepository(
      profile: const CaretakerProfile(
        id: 'u1',
        handle: 'mochi_fan',
        displayName: null,
        verifiedAt: null,
        xp: 30,
      ),
    );
    final c = await _bootToGuide(tester, [
      backendProblemsProvider.overrideWithValue(const []),
      authRepositoryProvider.overrideWithValue(repo),
    ]);
    expect(_label('NOT SIGNED IN'), findsOneWidget);

    await _tapButton(tester, 'SIGN IN');
    expect(find.byType(SignInScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'not-an-email');
    await _tapButton(tester, 'SEND CODE');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(repo.calls, isEmpty);

    await tester.enterText(find.byType(TextField).first, 'ana@example.com');
    await _tapButton(tester, 'SEND CODE');
    expect(repo.calls, ['send ana@example.com']);

    await tester.enterText(find.byType(TextField).last, '000000');
    await _tapButton(tester, 'VERIFY CODE');
    expect(find.text('That code did not work.'), findsOneWidget);
    expect(find.byType(SignInScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '123456');
    await _tapButton(tester, 'VERIFY CODE');
    expect(find.byType(SignInScreen), findsNothing);
    expect(_path(c), BoopRoutes.guide);
    expect(_label('UNVERIFIED'), findsOneWidget);
    expect(find.text('mochi_fan'), findsOneWidget);
    expect(find.textContaining('30 XP'), findsWidgets);

    await _tapButton(tester, 'SIGN OUT');
    expect(repo.calls.last, 'signOut');
    expect(_label('NOT SIGNED IN'), findsOneWidget);
  });

  testWidgets('browsing as a guest shows approximate-location access', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    final c = await _bootToGuide(tester, [
      backendProblemsProvider.overrideWithValue(const []),
      authRepositoryProvider.overrideWithValue(repo),
    ]);

    await _tapButton(tester, 'SIGN IN');
    await _tapButton(tester, 'BROWSE AS GUEST');
    expect(repo.calls, ['guest']);
    expect(find.byType(SignInScreen), findsNothing);
    expect(_path(c), BoopRoutes.guide);
    expect(_label('GUEST'), findsOneWidget);
    expect(find.textContaining('about 200 m'), findsOneWidget);
    expect(_label('SIGN OUT'), findsOneWidget);
  });
}
