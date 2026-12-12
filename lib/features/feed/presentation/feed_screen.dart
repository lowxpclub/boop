import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/shell/hud_page.dart';
import '../../../theme/lowxp_palette.dart';
import '../../../theme/lowxp_typography.dart';
import '../../../widgets/lowxp/lowxp.dart';

enum _Filter {
  all('ALL', 'No boops on the block yet.'),
  dogs('DOGS', 'No dogs logged yet.'),
  cats('CATS', 'No cats logged yet.'),
  sos('SOS', 'No SOS alerts. Alerts arrive in a later phase.');

  const _Filter(this.label, this.empty);
  final String label;
  final String empty;
}

/// Pack Feed tab. The neighbourhood feed is a later phase, so every filter
/// lands on an honest empty state.
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return HudPage(
      eyebrow: 'NEIGHBORHOOD FEED',
      title: 'quiet on the block',
      kana: 'なかま',
      intro:
          'Boops, feedings and SOS alerts from the pack will land here in a '
          'later phase.',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in _Filter.values)
              _Chip(
                filter: f,
                active: f == _filter,
                onTap: () {
                  if (f == _filter) return;
                  LowxpHaptics.tick();
                  setState(() => _filter = f);
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        HudCard(
          title: 'Feed',
          status: _filter.label,
          child: Column(
            children: [
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PetPortrait(kind: PetKind.dog, size: 56),
                  SizedBox(width: 10),
                  PetPortrait(kind: PetKind.cat, size: 56),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _filter.empty,
                textAlign: TextAlign.center,
                style: LowxpType.heading.copyWith(
                  color: p.highlight,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Boop a tag to start the story.',
                textAlign: TextAlign.center,
                style: LowxpType.body.copyWith(color: p.muted, fontSize: 12),
              ),
              const SizedBox(height: 18),
              OffsetTactileButton(
                label: 'GO BOOP',
                showArrow: true,
                semanticLabel: 'Go to the Boop tab',
                onPressed: () => context.go(BoopRoutes.boop),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.filter,
    required this.active,
    required this.onTap,
  });

  final _Filter filter;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Semantics(
      button: true,
      selected: active,
      label: 'Filter ${filter.label.toLowerCase()}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: LowxpMotion.of(context, LowxpMotion.fast),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: active ? p.accent : p.card,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: active ? p.accent : p.line),
              ),
              child: Text(
                filter.label,
                style: LowxpType.hud.copyWith(
                  color: active ? p.roseInk : p.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
