import 'package:flutter/material.dart';

import '../../theme/lowxp_palette.dart';
import '../../theme/lowxp_typography.dart';

enum PetKind { dog, cat }

/// Flat low-poly pet portrait (the mockup's dog and cat), drawn on a 64×64
/// grid. Stands in until final PS1-style mascot art lands.
class PetPortrait extends StatelessWidget {
  const PetPortrait({super.key, required this.kind, this.size = 64});

  final PetKind kind;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: kind == PetKind.dog ? const _DogPainter() : const _CatPainter(),
    ),
  );
}

/// Placeholder slot for a mascot illustration. Pass [image] once real art
/// exists; until then the flat portrait renders inside a soft frame.
class MascotSlot extends StatelessWidget {
  const MascotSlot({
    super.key,
    required this.kind,
    this.image,
    this.size = 72,
    this.caption,
  });

  final PetKind kind;
  final ImageProvider? image;
  final double size;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Semantics(
      image: true,
      label: '${kind.name} mascot placeholder',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(size * 12 / 64),
            child: SizedBox.square(
              dimension: size,
              child: image != null
                  ? Image(image: image!, fit: BoxFit.cover)
                  : PetPortrait(kind: kind, size: size),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 8),
            Text(caption!, style: LowxpType.hud.copyWith(color: p.muted)),
          ],
        ],
      ),
    );
  }
}

Path _poly(List<double> pts) {
  final path = Path()..moveTo(pts[0], pts[1]);
  for (var i = 2; i < pts.length; i += 2) {
    path.lineTo(pts[i], pts[i + 1]);
  }
  return path..close();
}

void _rrect(
  Canvas c,
  double x,
  double y,
  double w,
  double h,
  double r,
  Color k,
) => c.drawRRect(
  RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
  Paint()..color = k,
);

void _fill(Canvas c, List<double> pts, Color k) =>
    c.drawPath(_poly(pts), Paint()..color = k);

class _DogPainter extends CustomPainter {
  const _DogPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    const ink = Color(0xFF23192D);
    _rrect(canvas, 0, 0, 64, 64, 12, const Color(0xFF3B294A));
    _fill(canvas, [10, 20, 20, 14, 22, 34, 12, 36], const Color(0xFFC97B4B));
    _fill(canvas, [54, 20, 44, 14, 42, 34, 52, 36], const Color(0xFFC97B4B));
    _fill(canvas, [10, 24, 14, 26, 11, 29], const Color(0xFF3B294A));
    _fill(canvas, [
      18, 16, 46, 16, 50, 36, 44, 48, 20, 48, 14, 36, //
    ], const Color(0xFFE69F6B));
    _fill(canvas, [24, 33, 40, 33, 42, 45, 22, 45], const Color(0xFFF7EFE5));
    _rrect(canvas, 22, 25, 4, 5, 1, ink);
    _rrect(canvas, 38, 25, 4, 5, 1, ink);
    final white = Paint()..color = const Color(0xFFFFFFFF);
    canvas
      ..drawRect(const Rect.fromLTWH(23, 26, 1.5, 1.5), white)
      ..drawRect(const Rect.fromLTWH(39, 26, 1.5, 1.5), white);
    _fill(canvas, [29, 34, 35, 34, 32, 38], ink);
    canvas.drawPath(
      Path()
        ..moveTo(28, 41)
        ..quadraticBezierTo(32, 44, 36, 41),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    _rrect(canvas, 20, 48, 24, 5, 2, const Color(0xFFF28DA8));
    _rrect(canvas, 29, 51, 6, 6, 1, const Color(0xFFF7EFE5));
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(29, 51, 6, 6),
          const Radius.circular(1),
        ),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..drawRect(const Rect.fromLTWH(31, 53, 2, 2), Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_DogPainter old) => false;
}

class _CatPainter extends CustomPainter {
  const _CatPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    const fur = Color(0xFF1E1826);
    const rose = Color(0xFFF28DA8);
    const mint = Color(0xFF8AD6B5);
    _rrect(canvas, 0, 0, 64, 64, 12, const Color(0xFF2B223D));
    _fill(canvas, [14, 12, 26, 20, 14, 30], fur);
    _fill(canvas, [50, 12, 38, 20, 50, 30], fur);
    _fill(canvas, [16, 16, 23, 21, 16, 26], rose);
    _fill(canvas, [48, 16, 41, 21, 48, 26], rose);
    _fill(canvas, [16, 20, 48, 20, 50, 40, 42, 49, 22, 49, 14, 40], fur);
    _fill(canvas, [26, 32, 38, 32, 44, 47, 20, 47], const Color(0xFFF7EFE5));
    _rrect(canvas, 21, 28, 5, 4, 1, mint);
    _rrect(canvas, 38, 28, 5, 4, 1, mint);
    final pupil = Paint()..color = fur;
    canvas
      ..drawRect(const Rect.fromLTWH(23, 28, 2, 4), pupil)
      ..drawRect(const Rect.fromLTWH(40, 28, 2, 4), pupil);
    _fill(canvas, [30, 36, 34, 36, 32, 39], rose);
    final whisker = Paint()
      ..color = const Color(0xFF9B8BA8)
      ..strokeWidth = 1.5;
    canvas
      ..drawLine(const Offset(10, 36), const Offset(20, 37), whisker)
      ..drawLine(const Offset(10, 40), const Offset(20, 40), whisker)
      ..drawLine(const Offset(44, 37), const Offset(54, 36), whisker)
      ..drawLine(const Offset(44, 40), const Offset(54, 40), whisker);
    _rrect(canvas, 22, 49, 20, 4, 2, mint);
    canvas.drawCircle(
      const Offset(32, 54),
      3,
      Paint()..color = const Color(0xFFF2C57C),
    );
  }

  @override
  bool shouldRepaint(_CatPainter old) => false;
}
