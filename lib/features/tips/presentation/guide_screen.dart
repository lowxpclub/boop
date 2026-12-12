import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/shell/hud_page.dart';
import '../../../theme/lowxp_mode.dart';
import '../../../theme/lowxp_palette.dart';
import '../../../theme/lowxp_typography.dart';
import '../../../widgets/lowxp/lowxp.dart';

/// Guide & Profile tab: guest caretaker card, studio theme switch and the
/// field guide outline. Accounts and guides arrive in later phases.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return HudPage(
      eyebrow: 'CARETAKER',
      title: 'you & the pack',
      kana: 'ともだち',
      children: [
        HudCard(
          title: 'Guest caretaker',
          status: 'Not signed in',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const MascotSlot(kind: PetKind.cat, size: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'guest',
                          style: LowxpType.heading.copyWith(color: p.highlight),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sign-in arrives in a later phase.',
                          style: LowxpType.body.copyWith(
                            color: p.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const PixelProgressBar(
                value: 0,
                level: 1,
                label: '0 XP',
                semanticLabel: 'Caretaker XP',
              ),
              const SizedBox(height: 14),
              PixelProgressBar(
                value: 0,
                label: 'CARE STREAK · 0 DAYS',
                color: p.safe,
                semanticLabel: 'Care streak',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _ThemeCard(),
        const SizedBox(height: 16),
        HudCard(
          title: "Do's & don'ts field guide",
          child: Column(
            children: [
              for (final (i, topic) in const [
                'Approaching a stray',
                'Feeding without fuss',
                'When to call SOS',
              ].indexed) ...[
                if (i > 0) const DashedDivider(),
                _TopicRow(topic),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Column(
            children: [
              StudioSignature(color: p.muted),
              const SizedBox(height: 4),
              Text(
                'v0.1.0 · PHASE 1 SHELL',
                style: LowxpType.hud.copyWith(color: p.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeCard extends ConsumerWidget {
  const _ThemeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = LowxpPalette.of(context);
    final mode = ref.watch(lowxpModeProvider);
    return HudCard(
      title: 'Studio theme',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dusk is the default. Warm Paper is easier in daylight.',
            style: LowxpType.body.copyWith(color: p.muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (i, m) in LowxpMode.values.indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: OffsetTactileButton(
                    label: m.label,
                    variant: m == mode
                        ? OffsetTactileVariant.rose
                        : OffsetTactileVariant.ghost,
                    expand: true,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    semanticLabel: 'Use ${m.label.toLowerCase()} theme',
                    onPressed: () =>
                        ref.read(lowxpModeProvider.notifier).set(m),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow(this.topic);
  final String topic;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(Icons.pets_rounded, size: 16, color: p.peach),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              topic,
              style: LowxpType.body.copyWith(color: p.text, fontSize: 13),
            ),
          ),
          const HudTag('SOON'),
        ],
      ),
    );
  }
}
