import 'package:flutter/material.dart';

import '../../theme/lowxp_palette.dart';
import '../../theme/lowxp_typography.dart';
import 'lowxp_motion.dart';

enum OffsetTactileVariant {
  /// Cream (Dusk) / off-white (Paper) face, ink border, rose offset shadow.
  primary,

  /// Rose face, ink border, peach (Dusk) / ink (Paper) offset shadow.
  rose,

  /// Quiet raised card face, hairline border and a soft dark offset.
  ghost,
}

/// Flat, rounded button with a hard offset shadow. On press the face slides
/// 3 px onto its shadow and fires a light haptic tick.
class OffsetTactileButton extends StatefulWidget {
  const OffsetTactileButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = OffsetTactileVariant.primary,
    this.leading,
    this.showArrow = false,
    this.expand = false,
    this.semanticLabel,
    this.haptic = true,
    this.child,
    this.radius = 10,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  });

  final String label;
  final VoidCallback? onPressed;
  final OffsetTactileVariant variant;
  final Widget? leading;
  final bool showArrow;
  final bool expand;
  final String? semanticLabel;
  final bool haptic;
  final double radius;

  /// Replaces the default label row (the [label] is still used for semantics).
  final Widget? child;
  final EdgeInsetsGeometry padding;

  /// Shadow offset at rest; all but 1 px of it is consumed on press.
  static const depth = 4.0;

  @override
  State<OffsetTactileButton> createState() => _OffsetTactileButtonState();
}

class _OffsetTactileButtonState extends State<OffsetTactileButton> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  void _activate() {
    if (!_enabled) return;
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final p = LowxpPalette.of(context);
    final (
      face,
      ink,
      shadow,
      border,
      borderWidth,
      depth,
    ) = switch (widget.variant) {
      OffsetTactileVariant.primary => (
        p.buttonFace,
        p.buttonInk,
        p.buttonShadow,
        p.buttonInk,
        1.5,
        OffsetTactileButton.depth,
      ),
      OffsetTactileVariant.rose => (
        p.roseFace,
        p.roseInk,
        p.roseShadow,
        p.roseInk,
        1.5,
        OffsetTactileButton.depth,
      ),
      OffsetTactileVariant.ghost => (
        p.cardAlt,
        p.text,
        p.ghostShadow,
        p.line,
        1.0,
        3.0,
      ),
    };
    // Leave a 1 px sliver of shadow when pressed, like the mockup.
    final drop = _pressed ? depth - 1 : 0.0;
    final radius = BorderRadius.circular(widget.radius);
    final labelStyle = LowxpType.button.copyWith(
      color: ink,
      fontWeight: widget.variant == OffsetTactileVariant.ghost
          ? FontWeight.w600
          : FontWeight.w700,
    );

    final content = widget.child != null
        ? DefaultTextStyle.merge(
            style: labelStyle,
            child: IconTheme.merge(
              data: IconThemeData(color: ink),
              child: widget.child!,
            ),
          )
        : Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.leading != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: ink, size: 18),
                  child: widget.leading!,
                ),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: labelStyle,
                ),
              ),
              if (widget.showArrow) ...[
                const SizedBox(width: 10),
                ExcludeSemantics(child: Text('→', style: labelStyle)),
              ],
            ],
          );

    final body = Padding(
      padding: EdgeInsets.only(right: depth, bottom: depth),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_enabled)
            Positioned.fill(
              left: depth,
              top: depth,
              right: -depth,
              bottom: -depth,
              child: DecoratedBox(
                decoration: BoxDecoration(color: shadow, borderRadius: radius),
              ),
            ),
          AnimatedContainer(
            duration: LowxpMotion.of(context, const Duration(milliseconds: 80)),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(drop, drop, 0),
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            padding: widget.padding,
            decoration: BoxDecoration(
              color: face,
              borderRadius: radius,
              border: Border.all(color: border, width: borderWidth),
            ),
            child: content,
          ),
          if (_focused)
            Positioned.fill(
              left: -4,
              top: -4,
              right: -4 - depth,
              bottom: -4 - depth,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.radius + 4),
                    border: Border.all(color: p.accent, width: 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) {
            _setPressed(true);
            if (_enabled && widget.haptic) LowxpHaptics.press();
          },
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: _enabled ? _activate : null,
          child: Opacity(opacity: _enabled ? 1 : .45, child: body),
        ),
      ),
    );
  }
}
