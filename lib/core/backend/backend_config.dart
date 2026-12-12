import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Supabase connection settings, passed at build time with
/// `--dart-define-from-file=env/supabase.json` (see env/supabase.example.json).
///
/// Only the public client key belongs here: a publishable key
/// (`sb_publishable_...`) or the legacy anon JWT. Secret or service-role keys
/// bypass row level security and are rejected.
class BackendConfig {
  const BackendConfig({required this.url, required this.publishableKey});

  factory BackendConfig.fromEnvironment() => const BackendConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    publishableKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  final String url;
  final String publishableKey;

  static const runCommand =
      'flutter run --dart-define-from-file=env/supabase.json';

  /// Why this config cannot be used; empty when it is usable.
  List<String> get problems {
    final found = <String>[];
    final trimmedUrl = url.trim();
    if (trimmedUrl.isEmpty) {
      found.add('SUPABASE_URL is not set.');
    } else {
      final uri = Uri.tryParse(trimmedUrl);
      final local = uri != null && _localHosts.contains(uri.host);
      final validScheme =
          uri != null &&
          uri.host.isNotEmpty &&
          (uri.scheme == 'https' || (uri.scheme == 'http' && local));
      if (!validScheme) {
        found.add(
          'SUPABASE_URL must be an https:// URL '
          '(http:// is allowed only for a local Supabase).',
        );
      } else if (trimmedUrl.contains('YOUR-PROJECT-REF')) {
        found.add('SUPABASE_URL is still the example placeholder.');
      }
    }

    final key = publishableKey.trim();
    if (key.isEmpty) {
      found.add('SUPABASE_PUBLISHABLE_KEY is not set.');
    } else if (key.contains('REPLACE_ME')) {
      found.add('SUPABASE_PUBLISHABLE_KEY is still the example placeholder.');
    } else if (_looksSecret(key)) {
      found.add(
        'SUPABASE_PUBLISHABLE_KEY is a secret or service-role key. Use the '
        'publishable (or legacy anon) key; secret keys must never ship in an app.',
      );
    }
    return found;
  }

  bool get isConfigured => problems.isEmpty;

  static const _localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};

  static bool _looksSecret(String key) {
    if (key.startsWith('sb_secret_')) return true;
    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final claims = jsonDecode(payload);
      return claims is Map && claims['role'] == 'service_role';
    } on FormatException {
      return false;
    }
  }
}

/// Overridden in `main` with the values compiled into this build.
final backendConfigProvider = Provider<BackendConfig>(
  (ref) => BackendConfig.fromEnvironment(),
);
