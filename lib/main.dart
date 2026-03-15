import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:upflow_1/app/app.dart';
import 'package:upflow_1/core/config/app_config.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Read once so Sentry can tag environment.
  final config = AppConfig.fromEnvironment();

  try {
    await SupabaseConfig.initialize();
  } catch (e) {
    debugPrint('Supabase initialization failed: $e');
  }

  const dsn = String.fromEnvironment('SENTRY_DSN', defaultValue: '');
  if (dsn.trim().isEmpty) {
    runApp(const ProviderScope(child: UpflowApp()));
    return;
  }

  await SentryFlutter.init(
    (options) {
      options.dsn = dsn;
      options.environment = config.flavor.name;
      options.debug = kDebugMode;
      options.tracesSampleRate = kDebugMode ? 1.0 : 0.1;
    },
    appRunner: () => runApp(const ProviderScope(child: UpflowApp())),
  );
}
