import 'package:flutter/material.dart';

import '../../theme/lowxp_palette.dart';
import '../../theme/lowxp_typography.dart';
import '../../widgets/lowxp/lowxp.dart';
import 'hud_header.dart';

/// Scrollable tab page: slim header, eyebrow, Fredoka title with optional
/// kana accent and intro, then content. Bottom padding clears the
/// (extended-body) bottom HUD. Pages pushed over the shell pass [onBack]
/// to get a back chip above the title.
class HudPage extends StatelessWidget {
  const HudPage({
    super.key,
    required this.eyebrow,
    required this.title,
    this.intro,
    this.kana,
    this.onBack,
    required this.children,
  });

  final String eyebrow;
  final String title;
  final String? intro;
  final String? kana;
  final VoidCallback? onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    final pad = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: p.canvas,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, pad.top + 4, 20, pad.bottom + 116),
            children: [
              const HudHeader(),
              if (onBack != null) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: _BackChip(onPressed: onBack!),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EyebrowLabel(eyebrow),
                        const SizedBox(height: 8),
                        LowxpTitle(title),
                        if (intro != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            intro!,
                            style: LowxpType.body.copyWith(
                              color: p.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (kana != null) ...[
                    const SizedBox(width: 12),
                    VerticalKana(kana!),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _BackChip extends StatelessWidget {
  const _BackChip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Semantics(
      button: true,
      label: 'Back',
      excludeSemantics: true,
      onTap: onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          LowxpHaptics.tick();
          onPressed();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_back_rounded, size: 16, color: p.accentText),
              const SizedBox(width: 6),
              Text('BACK', style: LowxpType.hud.copyWith(color: p.accentText)),
            ],
          ),
        ),
      ),
    );
  }
}
