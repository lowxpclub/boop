import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/lowxp_palette.dart';
import '../../theme/lowxp_typography.dart';
import '../../widgets/lowxp/lowxp.dart';

/// Root of the four-tab app. Branch order (and route indices) follow the
/// product brief: Nearby, Boop, Feed, Guide/Profile. A static grain layer sits
/// over every tab.
class HudShell extends StatelessWidget {
  const HudShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _select(int index) {
    if (index != shell.currentIndex) LowxpHaptics.tick();
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    return Scaffold(
      backgroundColor: p.canvas,
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: [shell, const GrainOverlay()],
      ),
      bottomNavigationBar: BottomHud(
        currentIndex: shell.currentIndex,
        onSelect: _select,
      ),
    );
  }
}

/// Keeps every branch alive (like an IndexedStack) but cross-fades between
/// them, pauses tickers off-screen and hides inactive tabs from focus and
/// assistive tech.
class FadingBranchContainer extends StatelessWidget {
  const FadingBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final duration = LowxpMotion.of(context, const Duration(milliseconds: 200));
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          _Branch(
            active: i == currentIndex,
            duration: duration,
            child: children[i],
          ),
      ],
    );
  }
}

class _Branch extends StatelessWidget {
  const _Branch({
    required this.active,
    required this.duration,
    required this.child,
  });

  final bool active;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !active,
    child: ExcludeFocus(
      excluding: !active,
      child: ExcludeSemantics(
        excluding: !active,
        // The fade must sit outside TickerMode: muting its ticker would
        // freeze an outgoing branch at full opacity on top of the stack.
        child: AnimatedOpacity(
          opacity: active ? 1 : 0,
          duration: duration,
          curve: Curves.easeOut,
          child: TickerMode(enabled: active, child: child),
        ),
      ),
    ),
  );
}

class _NavSpec {
  const _NavSpec(this.label, this.icon, this.hint);
  final String label;
  final IconData icon;
  final String hint;
}

// Order follows the product brief and the route branch indices.
const _specs = [
  _NavSpec('MAP', Icons.map_outlined, 'Nearby map'),
  _NavSpec('BOOP', Icons.qr_code_scanner_rounded, 'Boop, scan a tag'),
  _NavSpec('FEED', Icons.newspaper_outlined, 'Pack feed'),
  _NavSpec('GUIDE', Icons.menu_book_outlined, 'Guide and profile'),
];

/// Compact bottom HUD: MAP · [BOOP] · FEED · GUIDE, with the rose BOOP key
/// raised [overhang] px above the bar.
class BottomHud extends StatelessWidget {
  const BottomHud({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  static const barHeight = 64.0;
  static const overhang = 20.0;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    Widget item(int i) => Expanded(
      child: _NavItem(
        spec: _specs[i],
        index: i,
        selected: currentIndex == i,
        onTap: () => onSelect(i),
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Main navigation',
      child: SizedBox(
        height: overhang + barHeight + bottomInset,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              top: overhang,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: p.nav,
                  border: Border(top: BorderSide(color: p.line)),
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.fromLTRB(12, 0, 12, bottomInset),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    item(0),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: _BoopKey(
                          selected: currentIndex == 1,
                          onTap: () => onSelect(1),
                        ),
                      ),
                    ),
                    item(2),
                    item(3),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.spec,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final _NavSpec spec;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    final tone = selected ? p.accentText : p.muted;
    final duration = LowxpMotion.of(context, LowxpMotion.fast);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: spec.hint,
      hint: 'Tab ${index + 1} of 4',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: BottomHud.overhang + 8),
          child: Align(
            alignment: Alignment.topCenter,
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? p.pill : p.pill.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(spec.icon, size: 20, color: tone),
                  const SizedBox(height: 3),
                  Text(
                    spec.label,
                    style: LowxpType.hud.copyWith(
                      fontSize: 9,
                      letterSpacing: .9,
                      color: tone,
                    ),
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

class _BoopKey extends StatelessWidget {
  const _BoopKey({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      hint: 'Tab 2 of 4',
      child: OffsetTactileButton(
        label: 'BOOP',
        semanticLabel: _specs[1].hint,
        variant: OffsetTactileVariant.rose,
        onPressed: onTap,
        haptic: false,
        radius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_specs[1].icon, size: 24),
            const SizedBox(height: 2),
            Text(
              'BOOP',
              style: LowxpType.hud.copyWith(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
