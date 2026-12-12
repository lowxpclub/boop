import 'package:boop/theme/lowxp_palette.dart';
import 'package:boop/theme/lowxp_theme.dart';
import 'package:boop/widgets/lowxp/lowxp.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? LowxpTheme.dusk,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('PixelProgressBar', () {
    test('fills whole segments and clamps out-of-range values', () {
      expect(PixelProgressBar.filledSegments(-1, 10), 0);
      expect(PixelProgressBar.filledSegments(.29, 10), 2);
      expect(PixelProgressBar.filledSegments(.3, 10), 3);
      expect(PixelProgressBar.filledSegments(7, 10), 10);
    });

    testWidgets('exposes a clamped percentage to assistive tech', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 300,
            child: PixelProgressBar(
              value: 1.6,
              level: 1,
              semanticLabel: 'Caretaker XP',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Caretaker XP')),
        matchesSemantics(label: 'Caretaker XP', value: '100%'),
      );
      semantics.dispose();
    });
  });

  group('OffsetTactileButton', () {
    testWidgets('fires onPressed with a light haptic tap', (tester) async {
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        },
      );
      var taps = 0;
      await tester.pumpWidget(
        _host(
          OffsetTactileButton(label: 'BOOP A TAG', onPressed: () => taps++),
        ),
      );
      await tester.tap(find.text('BOOP A TAG'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });

    testWidgets('disabled button ignores taps and reports disabled', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const OffsetTactileButton(label: 'LOCKED', onPressed: null)),
      );
      await tester.tap(find.text('LOCKED'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('LOCKED')),
        matchesSemantics(
          label: 'LOCKED',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          isFocusable: false,
        ),
      );
      semantics.dispose();
    });
  });

  group('renderDitherSky', () {
    double luminance(List<int> px, int width, int row) {
      var sum = 0;
      for (var x = 0; x < width; x++) {
        final i = (row * width + x) * 4;
        sum += px[i] + px[i + 1] + px[i + 2];
      }
      return sum / width;
    }

    test('is deterministic, opaque and warms toward the horizon', () {
      const w = 40, h = 120;
      final a = renderDitherSky(
        width: w,
        height: h,
        palette: LowxpPalette.dusk,
      );
      final b = renderDitherSky(
        width: w,
        height: h,
        palette: LowxpPalette.dusk,
      );
      expect(a.length, w * h * 4);
      expect(a, b);
      expect({for (var i = 3; i < a.length; i += 4) a[i]}, {255});
      expect(luminance(a, w, h - 1), greaterThan(luminance(a, w, 0) * 1.4));
    });

    test('seed only changes grain, not the gradient', () {
      const w = 16, h = 16;
      final a = renderDitherSky(
        width: w,
        height: h,
        palette: LowxpPalette.paper,
        seed: 1,
      );
      final b = renderDitherSky(
        width: w,
        height: h,
        palette: LowxpPalette.paper,
        seed: 2,
      );
      expect(a, isNot(equals(b)));
      for (var i = 0; i < a.length; i++) {
        expect((a[i] - b[i]).abs(), lessThanOrEqualTo(18));
      }
    });
  });

  testWidgets('HudCard renders an uppercase header and status', (tester) async {
    await tester.pumpWidget(
      _host(
        const HudCard(title: 'Pack map', status: 'Offline', child: Text('x')),
        theme: LowxpTheme.paper,
      ),
    );
    expect(find.text('PACK MAP'), findsOneWidget);
    expect(find.text('OFFLINE'), findsOneWidget);
  });
}
