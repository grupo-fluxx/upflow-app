import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class RevenueCatService {
  RevenueCatService();

  bool _configured = false;
  final _customerInfoController = StreamController<CustomerInfo>.broadcast();

  /// Stream of real-time entitlement changes from RevenueCat.
  Stream<CustomerInfo> get customerInfoStream => _customerInfoController.stream;

  String? _apiKeyForPlatform() {
    if (kIsWeb) return null;
    const iosKey = String.fromEnvironment('REVENUECAT_IOS_PUBLIC_KEY', defaultValue: '');
    const androidKey = String.fromEnvironment('REVENUECAT_ANDROID_PUBLIC_KEY', defaultValue: '');

    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return iosKey.isEmpty ? null : iosKey;
      case TargetPlatform.android:
        return androidKey.isEmpty ? null : androidKey;
      default:
        return null;
    }
  }

  Future<void> ensureConfigured({required String appUserId}) async {
    if (_configured) return;
    final apiKey = _apiKeyForPlatform();
    if (apiKey == null) {
      debugPrint('RevenueCatService: skipped configure (platform unsupported or missing key).');
      return;
    }

    try {
      if (kDebugMode) {
        await Purchases.setLogLevel(LogLevel.debug);
      }

      final config = PurchasesConfiguration(apiKey)..appUserID = appUserId;
      await Purchases.configure(config);
      _configured = true;

      Purchases.addCustomerInfoUpdateListener((info) {
        debugPrint('RevenueCatService: customerInfo updated — active entitlements: ${info.entitlements.active.keys}');
        _customerInfoController.add(info);
      });
    } catch (e) {
      debugPrint('RevenueCatService.ensureConfigured failed: $e');
      rethrow;
    }
  }

  bool get isConfigured => _configured;

  void dispose() {
    _customerInfoController.close();
  }

  Future<Offerings?> getOfferings() async {
    if (kIsWeb) return null;
    try {
      return await Purchases.getOfferings();
    } catch (e) {
      debugPrint('RevenueCatService.getOfferings failed: $e');
      rethrow;
    }
  }

  Future<CustomerInfo?> getCustomerInfo() async {
    if (kIsWeb) return null;
    try {
      return await Purchases.getCustomerInfo();
    } catch (e) {
      debugPrint('RevenueCatService.getCustomerInfo failed: $e');
      rethrow;
    }
  }

  Future<CustomerInfo?> restorePurchases() async {
    if (kIsWeb) return null;
    try {
      return await Purchases.restorePurchases();
    } catch (e) {
      debugPrint('RevenueCatService.restorePurchases failed: $e');
      rethrow;
    }
  }

  Future<CustomerInfo?> purchase({required Package package}) async {
    if (kIsWeb) return null;
    try {
      // ignore: deprecated_member_use
      final res = await Purchases.purchasePackage(package);
      return res.customerInfo;
    } on PlatformException catch (e) {
      // Cancel is not an error for UX.
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) return await getCustomerInfo();
      debugPrint('RevenueCatService.purchase PlatformException: $e');
      rethrow;
    } catch (e) {
      debugPrint('RevenueCatService.purchase failed: $e');
      rethrow;
    }
  }

  bool isPremiumFromCustomerInfo(CustomerInfo info) {
    // Convention: your entitlement identifier in RevenueCat should be "premium".
    // If your project uses a different id, adjust here.
    return info.entitlements.active.containsKey('premium');
  }
}
