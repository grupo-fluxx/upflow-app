import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Single place to send analytics + crash reporting signals.
///
/// - PostHog: product analytics (events/screens)
/// - Sentry: errors/performance (auto via sentry_flutter, plus user context)
class AnalyticsService {
  AnalyticsService({required String posthogApiKey, required String posthogHost})
      : _posthogApiKey = posthogApiKey,
        _posthogHost = posthogHost;

  final String _posthogApiKey;
  final String _posthogHost;

  bool _initialized = false;
  StreamSubscription<AuthState>? _authSub;

  bool get canInitialize => _posthogApiKey.trim().isNotEmpty && _posthogHost.trim().isNotEmpty;

  Future<void> initialize({required GoTrueClient supabaseAuth}) async {
    if (_initialized) return;

    if (!canInitialize) {
      debugPrint('AnalyticsService: skipped init (missing POSTHOG env).');
      _initialized = true;
      return;
    }

    try {
      final config = PostHogConfig(_posthogApiKey);

      // The posthog_flutter config surface varies a bit across versions.
      // Using `dynamic` keeps the integration compatible without blocking compilation.
      try {
        final d = config as dynamic;
        d.host = _posthogHost;
        d.debug = kDebugMode;
        d.captureApplicationLifecycleEvents = true;
      } catch (_) {}

      await Posthog().setup(config);

      // Keep user identity in sync with Supabase auth.
      _authSub = supabaseAuth.onAuthStateChange.listen((data) async {
        final user = data.session?.user;
        await syncUser(user);
      });

      await syncUser(supabaseAuth.currentUser);
    } catch (e) {
      debugPrint('AnalyticsService.initialize failed: $e');
    } finally {
      _initialized = true;
    }
  }

  Future<void> dispose() async {
    await _authSub?.cancel();
    _authSub = null;
  }

  Future<void> syncUser(User? user) async {
    try {
      if (!canInitialize) {
        // Still useful for Sentry.
        await _syncSentryUser(user);
        return;
      }

      if (user == null) {
        await Posthog().reset();
        await _syncSentryUser(null);
        return;
      }

      final props = <String, Object>{};
      final email = user.email;
      if (email != null && email.isNotEmpty) props['email'] = email;
      await Posthog().identify(userId: user.id, userProperties: props.isEmpty ? null : props);
      await _syncSentryUser(user);
    } catch (e) {
      debugPrint('AnalyticsService.syncUser failed: $e');
    }
  }

  Future<void> _syncSentryUser(User? user) async {
    try {
      final sentryUser = user == null ? null : SentryUser(id: user.id, email: user.email);
      await Sentry.configureScope((scope) => scope.setUser(sentryUser));
    } catch (e) {
      debugPrint('AnalyticsService._syncSentryUser failed: $e');
    }
  }

  Map<String, Object>? _sanitizeProps(Map<String, Object?> input) {
    if (input.isEmpty) return null;
    final out = <String, Object>{};
    for (final entry in input.entries) {
      final v = entry.value;
      if (v == null) continue;
      // PostHog expects JSON-serializable primitives; keep it conservative.
      if (v is String || v is num || v is bool) out[entry.key] = v;
    }
    return out.isEmpty ? null : out;
  }

  Future<void> capture(String event, {Map<String, Object?> properties = const {}}) async {
    if (!canInitialize) return;
    try {
      await Posthog().capture(eventName: event, properties: _sanitizeProps(properties));
    } catch (e) {
      debugPrint('AnalyticsService.capture failed ($event): $e');
    }
  }

  Future<void> screen(String screenName, {Map<String, Object?> properties = const {}}) async {
    if (!canInitialize) return;
    try {
      await Posthog().screen(screenName: screenName, properties: _sanitizeProps(properties));
    } catch (e) {
      debugPrint('AnalyticsService.screen failed ($screenName): $e');
    }
  }

  Future<void> captureError(Object error, StackTrace? stackTrace, {String? hint}) async {
    try {
      await Sentry.captureException(error,
          stackTrace: stackTrace, hint: Hint.withMap({'hint': hint}));
    } catch (e) {
      debugPrint('AnalyticsService.captureError failed: $e');
    }
  }
}

/// Small global bridge so router observers (which live outside Riverpod) can access analytics.
class AppAnalytics {
  static AnalyticsService? _instance;
  static AnalyticsService? get instance => _instance;

  static void bind(AnalyticsService? service) {
    _instance = service;
  }
}
