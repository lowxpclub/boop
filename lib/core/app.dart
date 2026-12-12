import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/lowxp_mode.dart';
import '../theme/lowxp_palette.dart';
import '../theme/lowxp_theme.dart';
import 'router/app_router.dart';

class BoopApp extends ConsumerWidget {
  const BoopApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(lowxpModeProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'boop.',
      debugShowCheckedModeBanner: false,
      theme: LowxpTheme.paper,
      darkTheme: LowxpTheme.dusk,
      themeMode: mode.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 320),
      themeAnimationCurve: Curves.easeOutCubic,
      routerConfig: router,
      builder: (context, child) {
        final theme = Theme.of(context);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: LowxpTheme.overlayFor(
            theme.brightness,
            LowxpPalette.of(context),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
