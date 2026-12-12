import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/feed/presentation/feed_screen.dart';
import '../../features/map/presentation/nearby_screen.dart';
import '../../features/scanner/presentation/boop_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/tips/presentation/guide_screen.dart';
import '../shell/hud_shell.dart';
import '../shell/lost_signal_screen.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: BoopRoutes.splash,
    errorBuilder: (context, state) => const LostSignalScreen(),
    routes: [
      GoRoute(
        path: BoopRoutes.splash,
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: const SplashScreen()),
      ),
      GoRoute(
        path: BoopRoutes.signIn,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 260),
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
          child: const SignInScreen(),
        ),
      ),
      StatefulShellRoute(
        pageBuilder: (context, state, shell) => CustomTransitionPage(
          key: const ValueKey('hud-shell'),
          transitionDuration: const Duration(milliseconds: 420),
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
          child: HudShell(shell: shell),
        ),
        navigatorContainerBuilder: (context, shell, children) =>
            FadingBranchContainer(
              currentIndex: shell.currentIndex,
              children: children,
            ),
        branches: [
          _branch(BoopRoutes.nearby, const NearbyScreen()),
          _branch(BoopRoutes.boop, const BoopScreen()),
          _branch(BoopRoutes.feed, const FeedScreen()),
          _branch(BoopRoutes.guide, const GuideScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      pageBuilder: (context, state) =>
          NoTransitionPage(key: state.pageKey, child: screen),
    ),
  ],
);
