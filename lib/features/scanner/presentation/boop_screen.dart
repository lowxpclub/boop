import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/shell/hud_page.dart';
import '../../../theme/lowxp_palette.dart';
import '../../../theme/lowxp_typography.dart';
import '../../../widgets/lowxp/lowxp.dart';

enum _BoopView { scan, studio }

/// Boop tab: the centre scan action. The camera, manual codes and tag studio
/// arrive in later phases; BOOP A TAG is an explicit dry run.
class BoopScreen extends StatefulWidget {
  const BoopScreen({super.key});

  static const dryRunMessage =
      'DRY RUN · SCANNER ARRIVES IN A LATER PHASE · NOTHING WAS SCANNED';

  @override
  State<BoopScreen> createState() => _BoopScreenState();
}

class _BoopScreenState extends State<BoopScreen> {
  _BoopView _view = _BoopView.scan;

  void _boop() {
    LowxpHaptics.boop();
    showLowxpToast(context, BoopScreen.dryRunMessage);
  }

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    final scan = _view == _BoopView.scan;
    return HudPage(
      eyebrow: 'SCAN STATION',
      title: 'say hi to the pack',
      intro:
          'Point at a collar tag to log a boop. Scanning arrives in a later '
          'phase.',
      children: [
        _Segmented(value: _view, onChanged: (v) => setState(() => _view = v)),
        const SizedBox(height: 14),
        if (scan) ...[
          const _Viewfinder(),
          const SizedBox(height: 16),
          OffsetTactileButton(
            label: 'BOOP A TAG',
            variant: OffsetTactileVariant.rose,
            haptic: false,
            expand: true,
            leading: Icon(
              Icons.qr_code_scanner_rounded,
              size: 18,
              color: p.roseInk,
            ),
            onPressed: _boop,
          ),
          const SizedBox(height: 16),
          const _ManualCode(),
        ] else
          const _StudioPlaceholder(),
        const SizedBox(height: 16),
        HudCard(
          title: 'Caretaker XP',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PixelProgressBar(
                value: 0,
                level: 1,
                label: '0 XP',
                semanticLabel: 'Caretaker XP',
              ),
              const SizedBox(height: 12),
              Text(
                'XP starts counting once real boops are logged.',
                style: LowxpType.body.copyWith(color: p.muted, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: p.accentText,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(44, 44),
                  ),
                  onPressed: () => context.go(BoopRoutes.guide),
                  child: Text(
                    'HOW XP WORKS →',
                    style: LowxpType.hud.copyWith(color: p.accentText),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.value, required this.onChanged});

  final _BoopView value;
  final ValueChanged<_BoopView> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    Widget option(_BoopView v, String label) {
      final active = v == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (active) return;
              LowxpHaptics.tick();
              onChanged(v);
            },
            child: AnimatedContainer(
              duration: LowxpMotion.of(context, LowxpMotion.fast),
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? p.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: LowxpType.hud.copyWith(
                  color: active ? p.roseInk : p.muted,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          option(_BoopView.scan, 'SCAN TAG'),
          const SizedBox(width: 6),
          option(_BoopView.studio, 'TAG STUDIO'),
        ],
      ),
    );
  }
}

class _Viewfinder extends StatefulWidget {
  const _Viewfinder();

  @override
  State<_Viewfinder> createState() => _ViewfinderState();
}

class _ViewfinderState extends State<_Viewfinder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _laser = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (lowxpReduceMotion(context)) {
      _laser
        ..stop()
        ..value = .5;
    } else if (!_laser.isAnimating) {
      _laser.repeat();
    }
  }

  @override
  void dispose() {
    _laser.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    const frame = 148.0;
    return Semantics(
      label: 'Camera viewfinder placeholder. Camera arrives in a later phase.',
      child: Container(
        height: 228,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: p.well,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.line),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: CustomPaint(painter: _GridPainter(p.line))),
            SizedBox.square(
              dimension: frame,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _BracketPainter(p.accent)),
                  ),
                  AnimatedBuilder(
                    animation: _laser,
                    builder: (context, _) {
                      // Ping-pong 8% → 88% → 8%, eased like the mockup.
                      final t = _laser.value < .5
                          ? _laser.value * 2
                          : (1 - _laser.value) * 2;
                      final y =
                          (.08 + .8 * Curves.easeInOut.transform(t)) * frame;
                      return Positioned(
                        left: frame * .06,
                        right: frame * .06,
                        top: y,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            color: p.accent,
                            boxShadow: [
                              BoxShadow(color: p.accent, blurRadius: 12),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  Center(
                    child: Text(
                      'ALIGN QR TAG',
                      style: LowxpType.hud.copyWith(
                        color: const Color(0xFFE8DFEE).withValues(alpha: .7),
                        fontSize: 9,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Text(
                'CAMERA OFF',
                style: LowxpType.hud.copyWith(
                  color: const Color(0xFFE8DFEE).withValues(alpha: .75),
                  fontSize: 9,
                  letterSpacing: 1.8,
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Text(
                'CAMERA ARRIVES IN A LATER PHASE',
                style: LowxpType.hud.copyWith(
                  color: const Color(0xFFE8DFEE).withValues(alpha: .75),
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: .35)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}

class _BracketPainter extends CustomPainter {
  const _BracketPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const l = 20.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;
    final w = size.width - 1, h = size.height - 1;
    final path = Path()
      ..moveTo(1, l)
      ..lineTo(1, 1)
      ..lineTo(l, 1)
      ..moveTo(w - l, 1)
      ..lineTo(w, 1)
      ..lineTo(w, l)
      ..moveTo(w, h - l)
      ..lineTo(w, h)
      ..lineTo(w - l, h)
      ..moveTo(l, h)
      ..lineTo(1, h)
      ..lineTo(1, h - l);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BracketPainter old) => old.color != color;
}

class _ManualCode extends StatelessWidget {
  const _ManualCode();

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return HudCard(
      title: 'Manual fallback code',
      status: 'Soon',
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: 'Manual tag code, unavailable until a later phase',
              enabled: false,
              excludeSemantics: true,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: p.canvas,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.line),
                ),
                child: Text(
                  '— — — —',
                  style: LowxpType.body.copyWith(
                    color: p.muted,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const OffsetTactileButton(
            label: 'BOOP',
            onPressed: null,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ],
      ),
    );
  }
}

class _StudioPlaceholder extends StatelessWidget {
  const _StudioPlaceholder();

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return HudCard(
      title: 'Tag studio',
      status: 'Later phase',
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: p.highlight,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: p.accent, width: 2),
            ),
            child: Icon(Icons.qr_code_2_rounded, size: 34, color: p.canvas),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Design and print collar tags for the pack. Nothing to print '
              'yet.',
              style: LowxpType.body.copyWith(color: p.text, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
