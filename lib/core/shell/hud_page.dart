import 'package:flutter/material.dart';

import '../../theme/lowxp_palette.dart';
import '../../theme/lowxp_typography.dart';
import '../../widgets/lowxp/lowxp.dart';
import 'hud_header.dart';

/// Scrollable tab page: slim header, eyebrow, Fredoka title with optional
/// kana accent and intro, then content. Bottom padding clears the
/// (extended-body) bottom HUD.
class HudPage extends StatelessWidget {
  const HudPage({
    super.key,
    required this.eyebrow,
    required this.title,
    this.intro,
    this.kana,
    required this.children,
  });

  final String eyebrow;
  final String title;
  final String? intro;
  final String? kana;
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
