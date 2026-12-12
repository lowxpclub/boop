import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../theme/lowxp_palette.dart';
import '../../../theme/lowxp_theme.dart';
import '../../../theme/lowxp_typography.dart';
import '../../../widgets/lowxp/lowxp.dart';

/// Start screen: dithered dusk sky with pixel stars, "boop." wordmark, the
/// pack duo, an LV 01 loader and "TAP TO ENTER". Tapping anywhere enters;
/// otherwise it auto-advances shortly after the loader reads READY TO BOOP.
///
/// The splash always renders in Dusk, whatever the app theme is.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Ten loader steps, 140 ms apart.
  static const loadDuration = Duration(milliseconds: 1400);
  static const holdDuration = Duration(milliseconds: 1200);

  static const loaderSteps = 10;

  static String loaderLabel(int step) => step >= loaderSteps
      ? 'READY TO BOOP'
      : step >= 6
      ? 'LOADING PACK...'
      : 'SNIFFING AREA...';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _load = AnimationController(
    vsync: this,
    duration: SplashScreen.loadDuration,
  )..addStatusListener(_onLoadStatus);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  Timer? _hold;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _intro.forward();
    _load.forward();
  }

  void _onLoadStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _leaving) return;
    LowxpHaptics.press();
    _hold = Timer(SplashScreen.holdDuration, _leave);
  }

  void _skip() {
    if (_leaving) return;
    LowxpHaptics.tick();
    _leave();
  }

  Future<void> _leave() async {
    if (_leaving || !mounted) return;
    _leaving = true;
    _hold?.cancel();
    if (!lowxpReduceMotion(context)) {
      await _exit.forward().orCancel.catchError((_) {});
    }
    if (mounted) context.go(BoopRoutes.nearby);
  }

  @override
  void dispose() {
    _hold?.cancel();
    _load.dispose();
    _intro.dispose();
    _exit.dispose();
    super.dispose();
  }

  Widget _reveal(double start, Widget child) {
    final curve = CurvedAnimation(
      parent: _intro,
      curve: Interval(start, (start + .5).clamp(0, 1), curve: LowxpMotion.out),
    );
    return AnimatedBuilder(
      animation: curve,
      builder: (context, child) => Opacity(
        opacity: curve.value,
        child: Transform.translate(
          offset: Offset(0, (1 - curve.value) * 8),
          child: child,
        ),
      ),
      child: child,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (lowxpReduceMotion(context)) _intro.value = 1;
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: LowxpTheme.dusk,
      child: Builder(builder: _buildDusk),
    );
  }

  Widget _buildDusk(BuildContext context) {
    final p = LowxpPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final wordSize = (width * .19).clamp(64.0, 96.0);
    final cream = p.highlight;

    final body = SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Column(
          children: [
            _reveal(
              0,
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Opacity(opacity: .9, child: StudioSignature(color: p.text)),
                    const Spacer(),
                    Opacity(
                      opacity: .7,
                      child: VerticalKana('ようこそ', color: p.peach),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _reveal(.1, _Welcome(color: cream, rule: p.accent)),
                      const SizedBox(height: 12),
                      _reveal(
                        .18,
                        BoopWordmark(size: wordSize, color: cream, glow: true),
                      ),
                      const SizedBox(height: 12),
                      _reveal(
                        .28,
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'boop a tag. look out for the pack.',
                                textAlign: TextAlign.center,
                                style: LowxpType.signature.copyWith(
                                  color: p.text,
                                  letterSpacing: .3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const BlinkingCursor(width: 7, height: 14),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _reveal(.38, const _DuoBadge()),
                    ],
                  ),
                ),
              ),
            ),
            _reveal(
              .5,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Loader(load: _load),
                  const SizedBox(height: 16),
                  OffsetTactileButton(
                    label: 'TAP TO ENTER',
                    showArrow: true,
                    expand: true,
                    onPressed: _skip,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: p.canvas,
      body: Semantics(
        button: true,
        label: 'boop. by lowxp.club. Loading. Tap to enter.',
        onTap: _skip,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _skip,
          child: AnimatedBuilder(
            animation: _exit,
            builder: (context, child) {
              final t = Curves.easeIn.transform(_exit.value);
              return Opacity(
                opacity: 1 - t,
                child: Transform.scale(scale: 1 + .03 * t, child: child),
              );
            },
            child: DitherGradientBackground(seed: 11, child: body),
          ),
        ),
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.color, required this.rule});

  final Color color;
  final Color rule;

  @override
  Widget build(BuildContext context) {
    Widget line() => Container(width: 16, height: 1.5, color: rule);
    return Opacity(
      opacity: .85,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          line(),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'WELCOME TO THE PACK',
              textAlign: TextAlign.center,
              style: LowxpType.hud.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
                letterSpacing: 2.2,
              ),
            ),
          ),
          const SizedBox(width: 8),
          line(),
        ],
      ),
    );
  }
}

/// Translucent plum badge used for the duo card and the loader so cream text
/// stays legible over the warm dithered horizon.
BoxDecoration _glassBadge(LowxpPalette p, {double alpha = .6}) => BoxDecoration(
  color: p.canvas.withValues(alpha: alpha),
  borderRadius: BorderRadius.circular(12),
  border: Border.all(color: const Color(0x26FFFFFF)),
);

class _DuoBadge extends StatelessWidget {
  const _DuoBadge();

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    final style = LowxpType.hud.copyWith(
      fontWeight: FontWeight.w500,
      letterSpacing: .4,
      height: 1.35,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: _glassBadge(p),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PetPortrait(kind: PetKind.dog, size: 32),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'INDIE STRAY TRACKER',
                  style: style.copyWith(
                    color: p.highlight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'QR TAGS • SHARED CARE',
                  style: style.copyWith(color: p.peach),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const PetPortrait(kind: PetKind.cat, size: 32),
        ],
      ),
    );
  }
}

class _Loader extends StatelessWidget {
  const _Loader({required this.load});
  final Animation<double> load;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    const steps = SplashScreen.loaderSteps;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: _glassBadge(p, alpha: .72),
      child: AnimatedBuilder(
        animation: load,
        builder: (context, _) {
          final step = 1 + (load.value * (steps - 1)).floor();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  LevelText(level: 1, color: p.highlight),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      SplashScreen.loaderLabel(step),
                      textAlign: TextAlign.end,
                      style: LowxpType.hud.copyWith(
                        color: p.highlight,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              PixelProgressBar(
                value: step / steps,
                segments: steps,
                animate: false,
                semanticLabel: 'Loading',
              ),
            ],
          );
        },
      ),
    );
  }
}
