import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'lowxp_palette.dart';
import 'lowxp_typography.dart';

abstract final class LowxpTheme {
  static final ThemeData dusk = _build(LowxpPalette.dusk, Brightness.dark);
  static final ThemeData paper = _build(LowxpPalette.paper, Brightness.light);

  static ThemeData _build(LowxpPalette p, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.roseInk,
      secondary: p.peach,
      onSecondary: p.buttonInk,
      tertiary: p.safe,
      onTertiary: p.canvas,
      error: p.sos,
      onError: p.canvas,
      surface: p.canvas,
      onSurface: p.text,
      surfaceContainerLowest: p.canvas,
      surfaceContainerLow: p.card,
      surfaceContainer: p.card,
      surfaceContainerHigh: p.cardAlt,
      surfaceContainerHighest: p.cardAlt,
      onSurfaceVariant: p.muted,
      outline: p.line,
      outlineVariant: p.line,
      inverseSurface: p.highlight,
      onInverseSurface: p.canvas,
    );

    TextStyle ink(TextStyle s) => s.copyWith(color: p.text);
    final textTheme = TextTheme(
      displayLarge: LowxpType.wordmark.copyWith(color: p.highlight),
      displayMedium: LowxpType.title.copyWith(color: p.highlight),
      headlineMedium: LowxpType.heading.copyWith(color: p.highlight),
      titleMedium: ink(LowxpType.body.copyWith(fontWeight: FontWeight.w700)),
      bodyLarge: ink(LowxpType.body.copyWith(fontSize: 14)),
      bodyMedium: ink(LowxpType.body),
      bodySmall: LowxpType.body.copyWith(fontSize: 12, color: p.muted),
      labelLarge: ink(LowxpType.button),
      labelMedium: ink(LowxpType.hud),
      labelSmall: LowxpType.hud.copyWith(fontSize: 9, color: p.muted),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: LowxpFonts.mono,
      textTheme: textTheme,
      scaffoldBackgroundColor: p.canvas,
      canvasColor: p.canvas,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: p.accent.withValues(alpha: .08),
      focusColor: p.accent.withValues(alpha: .22),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accent.withValues(alpha: .35),
      ),
      appBarTheme: AppBarTheme(systemOverlayStyle: overlayFor(brightness, p)),
      extensions: [p],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      // Toasts render their own pill (see showLowxpToast); keep the host bare.
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        insetPadding: EdgeInsets.fromLTRB(20, 0, 20, 112),
      ),
      dividerColor: p.line,
      iconTheme: IconThemeData(color: p.text, size: 20),
    );
  }

  /// Status / navigation bar styling that keeps icons legible on either theme.
  static SystemUiOverlayStyle overlayFor(Brightness b, LowxpPalette p) {
    final dark = b == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: p.nav,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }
}
