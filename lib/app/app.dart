import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/core/auth/token_refresh_service.dart';
import 'package:upflow_1/core/l10n/app_strings.dart';
import 'package:upflow_1/core/analytics/analytics_providers.dart';
import 'package:upflow_1/core/notifications/notifications_providers.dart';
import 'package:upflow_1/nav.dart';
import 'package:upflow_1/supabase/supabase_config.dart';
import 'package:upflow_1/theme.dart';

class UpflowApp extends ConsumerStatefulWidget {
  const UpflowApp({super.key});

  @override
  ConsumerState<UpflowApp> createState() => _UpflowAppState();
}

class _UpflowAppState extends ConsumerState<UpflowApp> {
  late TokenRefreshService _tokenRefreshService;

  @override
  void initState() {
    super.initState();

    // Initialize token refresh service
    _tokenRefreshService = TokenRefreshService();
    _tokenRefreshService.start();

    // Inicializa serviços que não podem depender do BuildContext.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final analytics = ref.read(analyticsServiceProvider);
      await analytics.initialize(supabaseAuth: SupabaseConfig.auth);

      final oneSignal = ref.read(oneSignalServiceProvider);
      await oneSignal.initialize(supabaseAuth: SupabaseConfig.auth);
    });
  }

  @override
  void dispose() {
    _tokenRefreshService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppStrings.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.router,
      localizationsDelegates: [
        AppStrings.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppStrings.supportedLocales,
    );
  }
}
