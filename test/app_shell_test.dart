import 'package:boop/core/app.dart';
import 'package:boop/core/router/app_router.dart';
import 'package:boop/core/router/routes.dart';
import 'package:boop/features/map/presentation/nearby_screen.dart';
import 'package:boop/features/scanner/presentation/boop_screen.dart';
import 'package:boop/features/splash/presentation/splash_screen.dart';
import 'package:boop/theme/lowxp_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Boots the full app on a phone-sized view with animations disabled (the
/// star field and pulses repeat forever otherwise) and records haptics.
Future<(ProviderContainer, List<String>)> _boot(
  WidgetTester tester, {
  bool animations = false,
}) async {
  tester.view
    ..physicalSize = const Size(1179, 2556)
    ..devicePixelRatio = 3;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: !animations);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  final haptics = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        haptics.add(call.arguments as String);
      }
      return null;
    },
  );

  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const BoopApp()),
  );
  await tester.pump();
  return (container, haptics);
}

String _path(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

Finder _richText(String text) => find.text(text, findRichText: true);

Future<void> _skipSplash(WidgetTester tester) async {
  await tester.tap(find.byType(SplashScreen));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('splash shows the boot screen and tapping skips to Nearby', (
    tester,
  ) async {
    final (container, haptics) = await _boot(tester);

    expect(_path(container), BoopRoutes.splash);
    expect(_richText('boop.'), findsOneWidget);
    expect(_richText('by lowxp.club'), findsOneWidget);
    expect(find.text('TAP TO ENTER'), findsOneWidget);
    expect(_richText('LV 01'), findsOneWidget);

    await _skipSplash(tester);

    expect(_path(container), BoopRoutes.nearby);
    expect(find.byType(NearbyScreen), findsOneWidget);
    expect(_richText('the block, mapped.'), findsOneWidget);
    expect(haptics, contains('HapticFeedbackType.selectionClick'));
  });

  testWidgets('splash auto-advances once the LV 01 loader completes', (
    tester,
  ) async {
    final (container, _) = await _boot(tester);
    await tester.pump(SplashScreen.loadDuration);
    await tester.pump(SplashScreen.holdDuration);
    await tester.pumpAndSettle();
    expect(_path(container), BoopRoutes.nearby);
  });

  testWidgets('bottom HUD navigates across all four tabs in brief order', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final (container, haptics) = await _boot(tester);
    await _skipSplash(tester);

    final tabs = {
      'Boop, scan a tag': BoopRoutes.boop,
      'Pack feed': BoopRoutes.feed,
      'Guide and profile': BoopRoutes.guide,
      'Nearby map': BoopRoutes.nearby,
    };
    for (final MapEntry(key: label, value: path) in tabs.entries) {
      await tester.tap(find.bySemanticsLabel(label));
      await tester.pumpAndSettle();
      expect(_path(container), path, reason: label);
    }
    expect(_richText('you & the pack.'), findsOneWidget);
    expect(
      haptics.where((h) => h == 'HapticFeedbackType.selectionClick').length,
      greaterThanOrEqualTo(4),
    );
    semantics.dispose();
  });

  testWidgets('leaving a tab fades it out with motion enabled', (tester) async {
    final semantics = tester.ensureSemantics();
    final (container, _) = await _boot(tester, animations: true);
    // Repeating star/pulse animations never settle, so step real frames.
    Future<void> frames() async {
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tester.tap(find.byType(SplashScreen));
    await frames();
    await tester.tap(find.bySemanticsLabel('Guide and profile'));
    await frames();
    await tester.tap(find.bySemanticsLabel('Nearby map'));
    await frames();

    expect(_path(container), BoopRoutes.nearby);
    // Read the live render opacity of each branch's outermost fade.
    double fade(String title) => tester
        .renderObject<RenderAnimatedOpacity>(
          find
              .ancestor(
                of: _richText(title),
                matching: find.byType(AnimatedOpacity),
              )
              .last,
        )
        .opacity
        .value;
    expect(fade('you & the pack.'), 0);
    expect(fade('the block, mapped.'), 1);
    semantics.dispose();
  });

  testWidgets('mode chip switches Dusk to Warm Paper and back', (tester) async {
    final semantics = tester.ensureSemantics();
    final (container, _) = await _boot(tester);
    await _skipSplash(tester);

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(NearbyScreen))).brightness;

    expect(container.read(lowxpModeProvider), LowxpMode.dusk);
    expect(brightness(), Brightness.dark);

    await tester.tap(find.bySemanticsLabel('Theme: Dusk'));
    await tester.pumpAndSettle();
    expect(container.read(lowxpModeProvider), LowxpMode.paper);
    expect(brightness(), Brightness.light);

    await tester.tap(find.bySemanticsLabel('Theme: Warm Paper'));
    await tester.pumpAndSettle();
    expect(container.read(lowxpModeProvider), LowxpMode.dusk);
    semantics.dispose();
  });

  testWidgets('BOOP A TAG is a clearly labelled dry run with haptics', (
    tester,
  ) async {
    final (container, haptics) = await _boot(tester);
    await _skipSplash(tester);
    container.read(routerProvider).go(BoopRoutes.boop);
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(BoopScreen),
        matching: find.text('BOOP A TAG'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(BoopScreen.dryRunMessage), findsOneWidget);
    expect(haptics, contains('HapticFeedbackType.mediumImpact'));
  });

  testWidgets('unknown routes land on the lost-signal screen', (tester) async {
    final (container, _) = await _boot(tester);
    container.read(routerProvider).go('/nowhere');
    await tester.pumpAndSettle();
    expect(find.text('BACK TO NEARBY'), findsOneWidget);
    await tester.tap(find.text('BACK TO NEARBY'));
    await tester.pumpAndSettle();
    expect(_path(container), BoopRoutes.nearby);
  });

  testWidgets('every screen fits a small phone in both themes', (tester) async {
    final (container, _) = await _boot(tester);
    tester.view
      ..physicalSize = const Size(640, 1136)
      ..devicePixelRatio = 2;
    for (final mode in LowxpMode.values) {
      container.read(lowxpModeProvider.notifier).set(mode);
      container.read(routerProvider).go(BoopRoutes.splash);
      await tester.pump();
      for (final route in BoopRoutes.branches) {
        container.read(routerProvider).go(route);
        await tester.pumpAndSettle();
      }
    }
    // Layout overflows surface as test exceptions.
    expect(tester.takeException(), isNull);
  });
}
