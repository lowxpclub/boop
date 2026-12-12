import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app.dart';
import 'core/backend/backend_config.dart';
import 'features/auth/data/auth_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(
    ProviderScope(overrides: await _backendOverrides(), child: const BoopApp()),
  );
}

/// Starts Supabase when this build has a usable config. Without one the app
/// still runs and the sign-in screen explains what is missing.
Future<List<Override>> _backendOverrides() async {
  final config = BackendConfig.fromEnvironment();
  final overrides = <Override>[backendConfigProvider.overrideWithValue(config)];
  final problems = config.problems;
  if (problems.isNotEmpty) {
    debugPrint('boop. backend not configured: ${problems.join(' ')}');
    return overrides;
  }
  try {
    await Supabase.initialize(
      url: config.url.trim(),
      publishableKey: config.publishableKey.trim(),
    );
    overrides.add(
      authRepositoryProvider.overrideWithValue(
        SupabaseAuthRepository(Supabase.instance.client),
      ),
    );
  } catch (error) {
    debugPrint('boop. Supabase failed to start: $error');
    overrides.add(
      backendProblemsProvider.overrideWithValue([
        'Supabase failed to start. Check SUPABASE_URL and the key.',
      ]),
    );
  }
  return overrides;
}
