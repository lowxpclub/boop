import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/lowxp_palette.dart';
import '../../theme/lowxp_typography.dart';
import '../../widgets/lowxp/lowxp.dart';
import '../router/routes.dart';

/// Unknown route (mostly reachable on web via a typed URL).
class LostSignalScreen extends StatelessWidget {
  const LostSignalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Scaffold(
      backgroundColor: p.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PetPortrait(kind: PetKind.dog, size: 56),
                  const SizedBox(height: 24),
                  const EyebrowLabel('ERR 404 · LOST SIGNAL'),
                  const SizedBox(height: 10),
                  const LowxpTitle('this path wandered off'),
                  const SizedBox(height: 10),
                  Text(
                    'nothing lives at this address. head back to the pack.',
                    style: LowxpType.body.copyWith(color: p.muted),
                  ),
                  const SizedBox(height: 28),
                  OffsetTactileButton(
                    label: 'BACK TO NEARBY',
                    showArrow: true,
                    onPressed: () => context.go(BoopRoutes.nearby),
                  ),
                ],
              ),
            ),
          ),
          const GrainOverlay(),
        ],
      ),
    );
  }
}
