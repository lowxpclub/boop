import 'package:flutter/material.dart';

/// Raw brand swatches (lowxp.club brief + the approved interactive mockup).
/// Prefer [LowxpPalette] in widgets so Dusk and Warm Paper stay in sync.
abstract final class LowxpSwatch {
  // Dusk
  static const deepPlum = Color(0xFF23192D);
  static const elevatedPlum = Color(0xFF2E213B);
  static const raisedPlum = Color(0xFF362745);
  static const nightPlum = Color(0xFF1D1426);
  static const sunsetPeach = Color(0xFFE69F93);
  static const pastelRose = Color(0xFFF28DA8);
  static const softLavender = Color(0xFFE8DFEE);
  static const mutedMist = Color(0xFF9B8BA8);
  static const warmCream = Color(0xFFF7EFE5);
  static const mint = Color(0xFF8AD6B5);
  static const amber = Color(0xFFF2C57C);
  static const coral = Color(0xFFE86A7A);

  // Warm Paper
  static const kraftPaper = Color(0xFFEFE6D8);
  static const offWhite = Color(0xFFFAF5EC);
  static const plumInk = Color(0xFF2D2036);
  static const dustyRose = Color(0xFFDF9A9A);
}

/// Semantic colour roles shared by every lowxp component.
@immutable
class LowxpPalette extends ThemeExtension<LowxpPalette> {
  const LowxpPalette({
    required this.canvas,
    required this.card,
    required this.cardAlt,
    required this.nav,
    required this.text,
    required this.muted,
    required this.highlight,
    required this.accent,
    required this.accentText,
    required this.peach,
    required this.line,
    required this.dash,
    required this.pill,
    required this.buttonFace,
    required this.buttonInk,
    required this.buttonShadow,
    required this.roseFace,
    required this.roseInk,
    required this.roseShadow,
    required this.ghostShadow,
    required this.track,
    required this.segmentEmpty,
    required this.safe,
    required this.caution,
    required this.sos,
    required this.mapGround,
    required this.mapRoad,
    required this.mapPark,
    required this.mapBlock,
    required this.well,
    required this.grain,
    required this.skyTop,
    required this.skyMid,
    required this.skyLow,
  });

  final Color canvas;
  final Color card;

  /// Raised surface inside cards: ghost buttons, inputs, inactive chips.
  final Color cardAlt;

  /// Bottom HUD bar.
  final Color nav;
  final Color text;
  final Color muted;

  /// Cream highlight (Dusk) / plum ink (Paper): headings and the wordmark.
  final Color highlight;

  /// Signature pink: wordmark period, cursor, active states, fills.
  final Color accent;

  /// Accent tuned to pass 4.5:1 as small text on canvas, card and pills.
  final Color accentText;
  final Color peach;

  /// 1 px HUD hairline.
  final Color line;

  /// Dashed divider ink.
  final Color dash;

  /// Tinted fill behind active nav items, pills and chips.
  final Color pill;
  final Color buttonFace;
  final Color buttonInk;
  final Color buttonShadow;
  final Color roseFace;
  final Color roseInk;
  final Color roseShadow;
  final Color ghostShadow;

  /// Pixel bar trough and empty segment.
  final Color track;
  final Color segmentEmpty;
  final Color safe;
  final Color caution;
  final Color sos;
  final Color mapGround;
  final Color mapRoad;
  final Color mapPark;
  final Color mapBlock;

  /// Deep inset used by the scanner viewfinder in both modes.
  final Color well;
  final Color grain;
  final Color skyTop;
  final Color skyMid;
  final Color skyLow;

  static const dusk = LowxpPalette(
    canvas: LowxpSwatch.deepPlum,
    card: LowxpSwatch.elevatedPlum,
    cardAlt: LowxpSwatch.raisedPlum,
    nav: LowxpSwatch.nightPlum,
    text: LowxpSwatch.softLavender,
    muted: LowxpSwatch.mutedMist,
    highlight: LowxpSwatch.warmCream,
    accent: LowxpSwatch.pastelRose,
    accentText: LowxpSwatch.pastelRose,
    peach: LowxpSwatch.sunsetPeach,
    line: Color(0x29E8DFEE),
    dash: Color(0x38E8DFEE),
    pill: Color(0x24F28DA8),
    buttonFace: LowxpSwatch.warmCream,
    buttonInk: LowxpSwatch.deepPlum,
    buttonShadow: LowxpSwatch.pastelRose,
    roseFace: LowxpSwatch.pastelRose,
    roseInk: LowxpSwatch.deepPlum,
    roseShadow: LowxpSwatch.sunsetPeach,
    ghostShadow: Color(0x40000000),
    track: Color(0x33000000),
    segmentEmpty: Color(0x339B8BA8),
    safe: LowxpSwatch.mint,
    caution: LowxpSwatch.amber,
    sos: LowxpSwatch.coral,
    mapGround: LowxpSwatch.nightPlum,
    mapRoad: Color(0xFF342644),
    mapPark: Color(0xFF243336),
    mapBlock: Color(0xFF281C35),
    well: Color(0xFF160F1D),
    grain: Color(0x0AFFFFFF),
    skyTop: LowxpSwatch.deepPlum,
    skyMid: Color(0xFF844A60),
    skyLow: LowxpSwatch.sunsetPeach,
  );

  static const paper = LowxpPalette(
    canvas: LowxpSwatch.kraftPaper,
    card: LowxpSwatch.offWhite,
    cardAlt: Color(0xFFF3EAD9),
    nav: Color(0xFFE7DCCB),
    text: LowxpSwatch.plumInk,
    // Mockup values (#7A6B82, #D97A92) fall below 4.5:1 for small text on
    // kraft, so text roles use deeper inks; fills keep the mockup tones.
    muted: Color(0xFF66576F),
    highlight: LowxpSwatch.plumInk,
    accent: Color(0xFFD97A92),
    accentText: Color(0xFF8A4257),
    peach: LowxpSwatch.dustyRose,
    line: Color(0x2E2D2036),
    dash: Color(0x3D2D2036),
    pill: Color(0x38DF9A9A),
    buttonFace: LowxpSwatch.offWhite,
    buttonInk: LowxpSwatch.plumInk,
    buttonShadow: LowxpSwatch.dustyRose,
    roseFace: LowxpSwatch.dustyRose,
    roseInk: LowxpSwatch.plumInk,
    roseShadow: LowxpSwatch.plumInk,
    ghostShadow: Color(0x262D2036),
    track: Color(0x122D2036),
    segmentEmpty: Color(0x332D2036),
    safe: Color(0xFF276B50),
    caution: Color(0xFF8A5A12),
    sos: Color(0xFFB23A4E),
    mapGround: Color(0xFFE5DAC7),
    mapRoad: LowxpSwatch.offWhite,
    mapPark: Color(0xFFD4E2D4),
    mapBlock: Color(0xFFEDE3D2),
    well: Color(0xFF2A1F33),
    grain: Color(0x0F2D2036),
    skyTop: LowxpSwatch.kraftPaper,
    skyMid: Color(0xFFE8C9BE),
    skyLow: LowxpSwatch.dustyRose,
  );

  static LowxpPalette of(BuildContext context) =>
      Theme.of(context).extension<LowxpPalette>() ?? dusk;

  List<Color> get _all => [
    canvas, card, cardAlt, nav, text, muted, highlight, accent, accentText, //
    peach, line, dash, pill, buttonFace, buttonInk, buttonShadow, roseFace,
    roseInk, roseShadow, ghostShadow, track, segmentEmpty, safe, caution, sos,
    mapGround, mapRoad, mapPark, mapBlock, well, grain, skyTop, skyMid, skyLow,
  ];

  static LowxpPalette _fromList(List<Color> c) => LowxpPalette(
    canvas: c[0],
    card: c[1],
    cardAlt: c[2],
    nav: c[3],
    text: c[4],
    muted: c[5],
    highlight: c[6],
    accent: c[7],
    accentText: c[8],
    peach: c[9],
    line: c[10],
    dash: c[11],
    pill: c[12],
    buttonFace: c[13],
    buttonInk: c[14],
    buttonShadow: c[15],
    roseFace: c[16],
    roseInk: c[17],
    roseShadow: c[18],
    ghostShadow: c[19],
    track: c[20],
    segmentEmpty: c[21],
    safe: c[22],
    caution: c[23],
    sos: c[24],
    mapGround: c[25],
    mapRoad: c[26],
    mapPark: c[27],
    mapBlock: c[28],
    well: c[29],
    grain: c[30],
    skyTop: c[31],
    skyMid: c[32],
    skyLow: c[33],
  );

  @override
  LowxpPalette copyWith({Color? accent, Color? canvas, Color? card}) {
    final c = _all;
    if (canvas != null) c[0] = canvas;
    if (card != null) c[1] = card;
    if (accent != null) c[7] = accent;
    return _fromList(c);
  }

  @override
  LowxpPalette lerp(LowxpPalette? other, double t) {
    if (other == null) return this;
    final a = _all, b = other._all;
    return _fromList([
      for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      other is LowxpPalette && _listEquals(_all, other._all);

  @override
  int get hashCode => Object.hashAll(_all);
}

bool _listEquals(List<Color> a, List<Color> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
