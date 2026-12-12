import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/shell/hud_page.dart';
import '../../../theme/lowxp_palette.dart';
import '../../../theme/lowxp_typography.dart';
import '../../../widgets/lowxp/lowxp.dart';

/// Nearby Map tab. Phase 1 shows a static illustration of the block, not a
/// live map: no location is read and no animals are plotted.
class NearbyScreen extends StatelessWidget {
  const NearbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return HudPage(
      eyebrow: 'NEARBY PACK',
      title: 'the block, mapped',
      kana: 'みまもり',
      intro:
          'The live pack map arrives in a later phase. Nothing here reads '
          'your location yet.',
      children: [
        const _BlockPreview(),
        const SizedBox(height: 16),
        HudCard(
          title: 'Pack on the block',
          status: 'Empty',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const PetPortrait(kind: PetKind.dog, size: 40),
                  const SizedBox(width: 8),
                  const PetPortrait(kind: PetKind.cat, size: 40),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'No strays logged yet. Booped tags will show up here '
                      'once scanning is live.',
                      style: LowxpType.body.copyWith(
                        color: p.text,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              OffsetTactileButton(
                label: 'BOOP A TAG',
                variant: OffsetTactileVariant.ghost,
                showArrow: true,
                expand: true,
                padding: const EdgeInsets.symmetric(vertical: 12),
                semanticLabel: 'Go to the Boop tab',
                onPressed: () => context.go(BoopRoutes.boop),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BlockPreview extends StatelessWidget {
  const _BlockPreview();

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Semantics(
      image: true,
      label: 'Illustrated neighbourhood preview. Not a live map.',
      child: Container(
        height: 228,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: p.mapGround,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.line),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _BlockPainter(p))),
            const Positioned(
              left: 12,
              top: 12,
              child: HudTag('PREVIEW · NOT LIVE'),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: p.card.withValues(alpha: .92),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.line),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_off_outlined, size: 14, color: p.muted),
                    const SizedBox(width: 6),
                    Text(
                      'LOCATION OFF',
                      style: LowxpType.hud.copyWith(color: p.muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dusk neighbourhood: a park, three blocks and the streets between them,
/// echoing the mockup's map at 350×320 design units.
class _BlockPainter extends CustomPainter {
  const _BlockPainter(this.p);
  final LowxpPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 350;
    final dy = (size.height - 320 * s) / 2;
    canvas
      ..save()
      ..translate(0, dy)
      ..scale(s);

    RRect r(double x, double y, double w, double h, double rad) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(rad),
        );

    final block = Paint()..color = p.mapBlock;
    canvas
      ..drawRRect(r(40, 75, 120, 95, 10), Paint()..color = p.mapPark)
      ..drawRRect(r(195, 45, 120, 80, 8), block)
      ..drawRRect(r(195, 165, 120, 110, 8), block)
      ..drawRRect(r(40, 200, 120, 90, 8), block);

    final road = Paint()
      ..color = p.mapRoad
      ..strokeWidth = 14;
    canvas
      ..drawLine(const Offset(-40, 182), const Offset(390, 182), road)
      ..drawLine(const Offset(176, -40), const Offset(176, 360), road)
      ..drawLine(const Offset(-40, 55), const Offset(176, 55), road)
      ..drawLine(const Offset(176, 145), const Offset(390, 145), road);

    // Dashed centre lines.
    final dash = Paint()
      ..color = p.muted.withValues(alpha: .35)
      ..strokeWidth = 1;
    for (double x = 0; x < 350; x += 12) {
      canvas.drawLine(Offset(x, 182), Offset(x + 5, 182), dash);
    }
    for (double y = 0; y < 320; y += 12) {
      canvas.drawLine(Offset(176, y), Offset(176, y + 5), dash);
    }

    // Trees in the park.
    final tree = Paint()..color = p.safe.withValues(alpha: .35);
    for (final c in const [
      Offset(64, 140),
      Offset(82, 150),
      Offset(130, 135),
      Offset(146, 152),
    ]) {
      canvas.drawCircle(c, 6, tree);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BlockPainter old) => old.p != p;
}
