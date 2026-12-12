/// Route paths. Branch order matches the bottom HUD: Nearby, Boop, Feed, Guide.
abstract final class BoopRoutes {
  static const splash = '/';
  static const nearby = '/nearby';
  static const boop = '/boop';
  static const feed = '/feed';
  static const guide = '/guide';

  /// Full-screen, outside the bottom HUD.
  static const signIn = '/sign-in';

  static const branches = [nearby, boop, feed, guide];
}
