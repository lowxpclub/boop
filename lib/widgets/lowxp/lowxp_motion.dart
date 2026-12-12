import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Honour the platform "reduce motion" / "remove animations" setting.
bool lowxpReduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

abstract final class LowxpMotion {
  /// Exponential ease-out used for entrances.
  static const Curve out = Cubic(.16, 1, .3, 1);
  static const fast = Duration(milliseconds: 110);
  static const medium = Duration(milliseconds: 260);
  static const slow = Duration(milliseconds: 620);

  static Duration of(BuildContext context, Duration d) =>
      lowxpReduceMotion(context) ? Duration.zero : d;
}

/// Haptics vocabulary — one place so the feel stays consistent.
abstract final class LowxpHaptics {
  static Future<void> tick() => HapticFeedback.selectionClick();
  static Future<void> press() => HapticFeedback.lightImpact();
  static Future<void> boop() => HapticFeedback.mediumImpact();
  static Future<void> ready() => HapticFeedback.heavyImpact();
}
