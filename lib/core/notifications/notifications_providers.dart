import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/core/notifications/onesignal_service.dart';

final oneSignalServiceProvider = Provider<OneSignalService>((ref) {
  const appId = String.fromEnvironment('ONESIGNAL_APP_ID', defaultValue: '');
  return OneSignalService(appId: appId);
});
