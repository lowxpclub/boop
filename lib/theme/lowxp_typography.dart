import 'package:flutter/material.dart';

/// lowxp.club type system.
///
/// * Wordmark, titles and names: Fredoka — rounded, soft, lowercase.
/// * HUD, labels and running copy: JetBrains Mono, uppercase HUD with
///   measured tracking.
abstract final class LowxpFonts {
  static const display = 'Fredoka';
  static const mono = 'JetBrainsMono';
}

abstract final class LowxpType {
  static const _bold = [FontVariation('wght', 700)];
  static const _semi = [FontVariation('wght', 600)];

  /// Splash-scale wordmark ("boop."). Tracking ≈ -0.025em.
  static const wordmark = TextStyle(
    fontFamily: LowxpFonts.display,
    fontWeight: FontWeight.w700,
    fontVariations: _bold,
    fontSize: 72,
    height: 1,
    letterSpacing: -1.8,
  );

  /// Screen titles, lowercase with a terminal pink period.
  static const title = TextStyle(
    fontFamily: LowxpFonts.display,
    fontWeight: FontWeight.w700,
    fontVariations: _bold,
    fontSize: 30,
    height: 1.1,
    letterSpacing: -.4,
  );

  /// Card headings, names and big numerals.
  static const heading = TextStyle(
    fontFamily: LowxpFonts.display,
    fontWeight: FontWeight.w600,
    fontVariations: _semi,
    fontSize: 20,
    height: 1.15,
  );

  /// Running copy.
  static const body = TextStyle(
    fontFamily: LowxpFonts.mono,
    fontSize: 13,
    height: 1.55,
  );

  /// Uppercase HUD labels: "LV 01", "QR TAGS". Tracking ≈ 0.12em.
  static const hud = TextStyle(
    fontFamily: LowxpFonts.mono,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 1.2,
  );

  /// Section eyebrows: "— NEARBY PACK". Tracking 0.18em, rose.
  static const eyebrow = TextStyle(
    fontFamily: LowxpFonts.mono,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 1.8,
  );

  /// Lowercase signatures: "by lowxp.club".
  static const signature = TextStyle(
    fontFamily: LowxpFonts.mono,
    fontSize: 12,
    height: 1.3,
    letterSpacing: 1.2,
  );

  /// Tactile button labels. Tracking 0.04em.
  static const button = TextStyle(
    fontFamily: LowxpFonts.mono,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: .52,
  );
}
