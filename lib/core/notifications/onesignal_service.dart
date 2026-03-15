import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OneSignalService {
  OneSignalService({required String appId}) : _appId = appId;

  final String _appId;
  bool _initialized = false;

  bool get canInitialize => !kIsWeb && _appId.trim().isNotEmpty;

  Future<void> initialize({required GoTrueClient supabaseAuth}) async {
    if (_initialized) return;
    if (!canInitialize) {
      debugPrint(
          'OneSignalService: skipped init (kIsWeb=$kIsWeb, appIdEmpty=${_appId.trim().isEmpty})');
      _initialized = true;
      return;
    }

    try {
      OneSignal.initialize(_appId);

      OneSignal.Notifications.addPermissionObserver((accepted) {
        debugPrint('OneSignal permission changed: accepted=$accepted');
      });

      OneSignal.Notifications.addClickListener((event) {
        final data = event.notification.additionalData;
        debugPrint('OneSignal notification clicked. additionalData=$data');
      });

      // Faz login/logout no OneSignal com base no auth do Supabase.
      supabaseAuth.onAuthStateChange.listen((data) async {
        final user = data.session?.user;
        await _syncExternalUser(user);
      });

      await _syncExternalUser(supabaseAuth.currentUser);
      _initialized = true;
    } catch (e) {
      debugPrint('OneSignalService.initialize failed: $e');
      // Não rethrow: push é opcional e não deve derrubar o app.
      _initialized = true;
    }
  }

  Future<void> _syncExternalUser(User? user) async {
    if (!canInitialize) return;

    try {
      if (user == null) {
        await OneSignal.logout();
        return;
      }

      // External user id = profiles.id (auth.users.id)
      await OneSignal.login(user.id);

      // Tags úteis para segmentação no OneSignal.
      final email = user.email;
      if (email != null && email.isNotEmpty) {
        await OneSignal.User.addTagWithKey('email', email);
      }

      await OneSignal.User.addTagWithKey('user_id', user.id);
    } catch (e) {
      debugPrint('OneSignalService._syncExternalUser failed: $e');
    }
  }

  Future<bool> requestPermission({bool fallbackToSettings = true}) async {
    if (!canInitialize) return false;
    try {
      return await OneSignal.Notifications.requestPermission(fallbackToSettings);
    } catch (e) {
      debugPrint('OneSignalService.requestPermission failed: $e');
      return false;
    }
  }

  Future<void> setPushEnabled(bool enabled) async {
    if (!canInitialize) return;
    try {
      // Quando false, o SDK deixa de receber notificações.
      if (enabled) {
        await OneSignal.User.pushSubscription.optIn();
      } else {
        await OneSignal.User.pushSubscription.optOut();
      }
    } catch (e) {
      debugPrint('OneSignalService.setPushEnabled failed: $e');
    }
  }

  Future<void> setNotificationTimeTag(String? hhmm) async {
    if (!canInitialize) return;
    try {
      if (hhmm == null || hhmm.trim().isEmpty) {
        await OneSignal.User.removeTag('notif_time');
        return;
      }
      await OneSignal.User.addTagWithKey('notif_time', hhmm);
    } catch (e) {
      debugPrint('OneSignalService.setNotificationTimeTag failed: $e');
    }
  }
}
