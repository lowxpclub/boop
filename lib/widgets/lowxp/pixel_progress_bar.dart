import 'package:flutter/material.dart';

import '../../theme/lowxp_palette.dart';
import '../../theme/lowxp_typography.dart';
import 'lowxp_motion.dart';

/// Segmented RPG bar for caretaker XP and shared care streaks.
///
/// With [level] or [label] set, a HUD row ("LV 01" left, label right) sits
/// above the bar.
class PixelProgressBar extends StatelessWidget {
  const PixelProgressBar({
    super.key,
    required this.value,
    this.segments = 10,
    this.level,
    this.label,
    this.color,
    this.semanticLabel,
    this.height = 8,
    this.animate = true,
  });

  /// 0–1; clamped.
  final double value;
  final int segments;
  final int? level;
  final String? label;
  final Color? color;
  final String? semanticLabel;
  final double height;
  final bool animate;

  static int filledSegments(double value, int segments) =>
      (value.clamp(0.0, 1.0) * segments + 1e-9).floor();

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    final filled = filledSegments(value, segments);
    final pct = (value.clamp(0.0, 1.0) * 100).round();
    final fill = color ?? p.accent;
    final duration = animate
        ? LowxpMotion.of(context, LowxpMotion.medium)
        : Duration.zero;

    final bar = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.track,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          for (var i = 0; i < segments; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: AnimatedContainer(
                duration: duration,
                curve: LowxpMotion.out,
                height: height,
                decoration: BoxDecoration(
                  color: i < filled ? fill : p.segmentEmpty,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return Semantics(
      label: semanticLabel,
      value: '$pct%',
      excludeSemantics: semanticLabel != null,
      child: level == null && label == null
          ? bar
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (level != null) LevelText(level: level!),
                    const Spacer(),
                    if (label != null)
                      Text(
                        label!,
                        style: LowxpType.hud.copyWith(color: p.muted),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                bar,
              ],
            ),
    );
  }
}

/// "LV 01" with the level digits in rose.
class LevelText extends StatelessWidget {
  const LevelText({super.key, required this.level, this.color});

  final int level;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'LV '),
          TextSpan(
            text: level.toString().padLeft(2, '0'),
            style: TextStyle(color: p.accentText),
          ),
        ],
      ),
      style: LowxpType.hud.copyWith(
        color: color ?? p.highlight,
        letterSpacing: 2,
      ),
    );
  }
}
