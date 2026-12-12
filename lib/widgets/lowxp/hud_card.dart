import 'package:flutter/material.dart';

import '../../theme/lowxp_palette.dart';
import '../../theme/lowxp_typography.dart';

/// Rounded HUD panel: 1 px hairline, optional uppercase header with a status
/// tag, then a dashed divider above the body.
class HudCard extends StatelessWidget {
  const HudCard({
    super.key,
    this.title,
    this.status,
    this.statusColor,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
  });

  final String? title;
  final String? status;
  final Color? statusColor;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.line),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title!.toUpperCase(),
                        style: LowxpType.eyebrow.copyWith(color: p.muted),
                      ),
                    ),
                  ),
                  if (status != null)
                    HudTag(status!, color: statusColor ?? p.accentText),
                ],
              ),
              const SizedBox(height: 12),
              const DashedDivider(),
              const SizedBox(height: 14),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// Small rounded status pill: "SOON", "OFFLINE", "PHASE 1".
class HudTag extends StatelessWidget {
  const HudTag(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.pill,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Text(
          text.toUpperCase(),
          style: LowxpType.hud.copyWith(
            fontSize: 9,
            letterSpacing: .9,
            color: color ?? p.accentText,
          ),
        ),
      ),
    );
  }
}

class DashedDivider extends StatelessWidget {
  const DashedDivider({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    width: double.infinity,
    child: CustomPaint(
      painter: _DashPainter(color ?? LowxpPalette.of(context).dash),
    ),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 4, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
