import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/core/analytics/analytics_service.dart';

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  const apiKey = String.fromEnvironment('POSTHOG_API_KEY', defaultValue: '');
  const host = String.fromEnvironment('POSTHOG_HOST', defaultValue: '');
  final service = AnalyticsService(posthogApiKey: apiKey, posthogHost: host);

  // Bind for router observers.
  AppAnalytics.bind(service);

  ref.onDispose(() async {
    await service.dispose();
    if (identical(AppAnalytics.instance, service)) AppAnalytics.bind(null);
  });

  return service;
});
