import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/lowxp_palette.dart';
import '../../theme/lowxp_typography.dart';
import 'lowxp_motion.dart';

/// "boop." in Fredoka with the signature pastel-pink terminal period.
class BoopWordmark extends StatelessWidget {
  const BoopWordmark({
    super.key,
    this.size = 72,
    this.word = 'boop',
    this.color,
    this.glow = false,
  });

  final double size;
  final String word;
  final Color? color;

  /// Soft plum drop glow used over the dithered splash sky.
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Semantics(
      header: true,
      label: '$word.',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: word),
            TextSpan(
              text: '.',
              style: TextStyle(color: p.accent),
            ),
          ],
        ),
        style: LowxpType.wordmark.copyWith(
          fontSize: size,
          letterSpacing: -size * .025,
          color: color ?? p.highlight,
          shadows: glow
              ? const [
                  Shadow(
                    color: Color(0x9923192D),
                    offset: Offset(0, 4),
                    blurRadius: 20,
                  ),
                ]
              : null,
        ),
      ),
    );
  }
}

/// Lowercase screen title with a rose terminal period: "the block, mapped."
class LowxpTitle extends StatelessWidget {
  const LowxpTitle(this.text, {super.key, this.size});

  final String text;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: text),
            TextSpan(
              text: '.',
              style: TextStyle(color: p.accent),
            ),
          ],
        ),
        style: LowxpType.title.copyWith(
          color: p.highlight,
          fontSize: size ?? LowxpType.title.fontSize,
        ),
      ),
    );
  }
}

/// Section label in the studio voice: "— NEARBY PACK".
class EyebrowLabel extends StatelessWidget {
  const EyebrowLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Text(
      '— ${text.toUpperCase()}',
      style: LowxpType.eyebrow.copyWith(color: color ?? p.accentText),
    );
  }
}

/// 8×16 rose block that blinks on a hard 1 s step. Solid when the platform
/// asks for reduced motion.
class BlinkingCursor extends StatefulWidget {
  const BlinkingCursor({super.key, this.width = 8, this.height = 16});

  final double width;
  final double height;

  @override
  State<BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<BlinkingCursor> {
  Timer? _timer;
  bool _on = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    _on = true;
    final ticking = TickerMode.of(context);
    if (!lowxpReduceMotion(context) && ticking) {
      _timer = Timer.periodic(
        const Duration(milliseconds: 500),
        (_) => setState(() => _on = !_on),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Opacity(
      opacity: _on ? 1 : 0,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: ColoredBox(color: LowxpPalette.of(context).accent),
      ),
    ),
  );
}

/// Small vertical kana accent (ようこそ, みまもり). Decorative.
class VerticalKana extends StatelessWidget {
  const VerticalKana(this.text, {super.key, this.color, this.size = 12});

  final String text;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    final style = TextStyle(
      fontSize: size,
      height: 1.25,
      color: color ?? p.peach,
      fontWeight: FontWeight.w500,
    );
    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final ch in text.characters)
            Padding(
              padding: EdgeInsets.only(bottom: size * .25),
              child: Text(ch, style: style),
            ),
        ],
      ),
    );
  }
}

/// Tiny 4-point pixel star sparkle.
class PixelSparkle extends StatelessWidget {
  const PixelSparkle({super.key, this.color, this.pixel = 2});

  final Color? color;
  final double pixel;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(pixel * 5),
      painter: _SparklePainter(color ?? LowxpPalette.of(context).accent, pixel),
    ),
  );
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color, this.pixel);
  final Color color;
  final double pixel;

  static const _cells = [(2, 0), (2, 1), (0, 2), (1, 2), (2, 2), (3, 2)];
  static const _tail = [(4, 2), (2, 3), (2, 4)];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final (x, y) in [..._cells, ..._tail]) {
      canvas.drawRect(Rect.fromLTWH(x * pixel, y * pixel, pixel, pixel), paint);
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) =>
      old.color != color || old.pixel != pixel;
}

/// Studio signature: "by lowxp.club" with a bold "lowxp" and rose ".club".
class StudioSignature extends StatelessWidget {
  const StudioSignature({super.key, this.color, this.size = 12});

  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Semantics(
      label: 'by lowxp.club',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'by '),
            const TextSpan(
              text: 'lowxp',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(
              text: '.club',
              style: TextStyle(color: p.accentText),
            ),
          ],
        ),
        style: LowxpType.signature.copyWith(
          fontSize: size,
          color: color ?? p.text,
        ),
      ),
    );
  }
}

/// Cozy paper grain: 0.75 px dots on a 4 px grid. Paint once, never animates.
class GrainOverlay extends StatelessWidget {
  const GrainOverlay({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _GrainPainter(LowxpPalette.of(context).grain),
      ),
    ),
  );
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final points = <Offset>[
      for (var y = 2.0; y < size.height; y += 4)
        for (var x = 2.0; x < size.width; x += 4) Offset(x, y),
    ];
    canvas.drawPoints(
      ui.PointMode.points,
      points,
      Paint()
        ..color = color
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GrainPainter old) => old.color != color;
}

/// Mockup-style toast: cream (Dusk) / ink (Paper) pill with a rose border and
/// hard rose offset shadow.
void showLowxpToast(BuildContext context, String message) {
  final p = LowxpPalette.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        padding: EdgeInsets.zero,
        duration: const Duration(seconds: 3),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: p.highlight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.accent, width: 1.5),
            boxShadow: [BoxShadow(color: p.accent, offset: const Offset(4, 4))],
          ),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: LowxpType.hud.copyWith(
              color: p.canvas,
              fontSize: 11,
              letterSpacing: .6,
              height: 1.45,
            ),
          ),
        ),
      ),
    );
}
