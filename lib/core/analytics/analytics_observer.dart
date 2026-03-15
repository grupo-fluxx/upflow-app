import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:upflow_1/core/analytics/analytics_service.dart';

class AnalyticsRouteObserver extends NavigatorObserver {
  AnalyticsRouteObserver();

  void _track(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name == null || name.isEmpty) return;

    final analytics = AppAnalytics.instance;
    if (analytics == null) return;

    // Keep screen names stable; avoid dumping full URLs with ids.
    analytics.screen(name);
    if (kDebugMode) debugPrint('AnalyticsRouteObserver: screen=$name');
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _track(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _track(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _track(previousRoute);
  }
}
