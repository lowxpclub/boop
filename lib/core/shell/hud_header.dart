import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/lowxp_mode.dart';
import '../../theme/lowxp_palette.dart';
import '../../theme/lowxp_typography.dart';
import '../../widgets/lowxp/lowxp.dart';

/// Slim top strip shared by every tab: small wordmark and the Dusk / Warm
/// Paper toggle.
class HudHeader extends StatelessWidget {
  const HudHeader({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 52,
    child: Row(children: [BoopWordmark(size: 26), Spacer(), ModeChip()]),
  );
}

/// Rounded moon / sun chip that flips between Dusk and Warm Paper.
class ModeChip extends ConsumerWidget {
  const ModeChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = LowxpPalette.of(context);
    final dusk = ref.watch(lowxpModeProvider) == LowxpMode.dusk;
    void toggle() {
      LowxpHaptics.press();
      ref.read(lowxpModeProvider.notifier).toggle();
    }

    return Semantics(
      container: true,
      button: true,
      label: 'Theme: ${dusk ? 'Dusk' : 'Warm Paper'}',
      hint: 'Switch to ${dusk ? 'Warm Paper' : 'Dusk'}',
      excludeSemantics: true,
      onTap: toggle,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Container(
              padding: const EdgeInsets.fromLTRB(9, 6, 11, 6),
              decoration: BoxDecoration(
                color: p.cardAlt,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: p.line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    dusk ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                    size: 14,
                    color: p.accentText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    dusk ? 'DUSK' : 'PAPER',
                    style: LowxpType.hud.copyWith(color: p.text, fontSize: 9),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
