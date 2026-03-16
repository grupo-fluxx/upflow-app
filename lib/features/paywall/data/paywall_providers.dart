import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:upflow_1/core/analytics/analytics_events.dart';
import 'package:upflow_1/core/analytics/analytics_providers.dart';
import 'package:upflow_1/features/paywall/data/paywall_models.dart';
import 'package:upflow_1/features/paywall/data/revenuecat_service.dart';
import 'package:upflow_1/features/profile/data/profile_providers.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

final revenueCatServiceProvider = Provider<RevenueCatService>((ref) {
  final service = RevenueCatService();
  ref.onDispose(service.dispose);
  return service;
});

final paywallControllerProvider =
    NotifierProvider<PaywallController, PaywallState>(PaywallController.new);

class PaywallController extends Notifier<PaywallState> {
  StreamSubscription<CustomerInfo>? _customerInfoSub;

  @override
  PaywallState build() {
    ref.onDispose(() => _customerInfoSub?.cancel());
    return PaywallState.loading;
  }

  Future<void> load() async {
    final user = SupabaseConfig.auth.currentUser;
    if (user == null) {
      state = const PaywallState(isLoading: false, isPremium: false, error: 'Usuário não logado.');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      // First: server source of truth (fast).
      final profile = await ref.read(myProfileProvider.future);
      final serverPremium = (profile.subscriptionStatus ?? '') == 'premium' ||
          (profile.subscriptionStatus ?? '') == 'trial';

      // Then: try RevenueCat (client source of truth for native platforms).
      final rc = ref.read(revenueCatServiceProvider);
      await rc.ensureConfigured(appUserId: user.id);

      String? priceLabel;
      bool premium = serverPremium;

      if (!kIsWeb && rc.isConfigured) {
        final info = await rc.getCustomerInfo();
        if (info != null) premium = premium || rc.isPremiumFromCustomerInfo(info);

        final offerings = await rc.getOfferings();
        final current = offerings?.current;
        final pkg =
            current?.availablePackages.isNotEmpty == true ? current!.availablePackages.first : null;
        if (pkg != null) priceLabel = pkg.storeProduct.priceString;

        // Listen for real-time entitlement changes.
        _customerInfoSub?.cancel();
        _customerInfoSub = rc.customerInfoStream.listen(_onCustomerInfoUpdate);
      }

      state = state.copyWith(isLoading: false, isPremium: premium, priceLabel: priceLabel);
    } catch (e) {
      debugPrint('PaywallController.load failed: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void _onCustomerInfoUpdate(CustomerInfo info) {
    final rc = ref.read(revenueCatServiceProvider);
    final premium = rc.isPremiumFromCustomerInfo(info);
    if (premium != state.isPremium) {
      state = state.copyWith(isPremium: premium);
      ref.invalidate(myProfileProvider);
    }
  }

  /// Re-check premium status (e.g. when app returns from background).
  Future<void> refreshPremiumStatus() async {
    final user = SupabaseConfig.auth.currentUser;
    if (user == null) return;

    try {
      ref.invalidate(myProfileProvider);
      final profile = await ref.read(myProfileProvider.future);
      final serverPremium = (profile.subscriptionStatus ?? '') == 'premium' ||
          (profile.subscriptionStatus ?? '') == 'trial';

      bool premium = serverPremium;

      final rc = ref.read(revenueCatServiceProvider);
      if (!kIsWeb && rc.isConfigured) {
        final info = await rc.getCustomerInfo();
        if (info != null) premium = premium || rc.isPremiumFromCustomerInfo(info);
      }

      state = state.copyWith(isPremium: premium);
    } catch (e) {
      debugPrint('PaywallController.refreshPremiumStatus failed: $e');
    }
  }

  Future<void> purchasePrimary() async {
    final user = SupabaseConfig.auth.currentUser;
    if (user == null) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final rc = ref.read(revenueCatServiceProvider);
      await rc.ensureConfigured(appUserId: user.id);
      final offerings = await rc.getOfferings();
      final current = offerings?.current;
      final pkg =
          current?.availablePackages.isNotEmpty == true ? current!.availablePackages.first : null;
      if (pkg == null) throw StateError('Nenhum pacote disponível no RevenueCat.');

      final info = await rc.purchase(package: pkg);
      final premium = info != null && rc.isPremiumFromCustomerInfo(info);

      await ref.read(analyticsServiceProvider).capture(
        AnalyticsEvents.paywallPurchaseSuccess,
        properties: {'premium': premium, 'platform': kIsWeb ? 'web' : 'native'},
      );

      ref.invalidate(myProfileProvider);

      state = state.copyWith(isLoading: false, isPremium: premium);
    } catch (e) {
      debugPrint('PaywallController.purchasePrimary failed: $e');
      await ref.read(analyticsServiceProvider).capture(
        AnalyticsEvents.paywallPurchaseFailed,
        properties: {'error': e.toString(), 'platform': kIsWeb ? 'web' : 'native'},
      );
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> restore() async {
    final user = SupabaseConfig.auth.currentUser;
    if (user == null) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final rc = ref.read(revenueCatServiceProvider);
      await rc.ensureConfigured(appUserId: user.id);
      final info = await rc.restorePurchases();
      final premium = info != null && rc.isPremiumFromCustomerInfo(info);

      await ref.read(analyticsServiceProvider).capture(
        AnalyticsEvents.paywallRestore,
        properties: {'premium': premium, 'platform': kIsWeb ? 'web' : 'native'},
      );

      ref.invalidate(myProfileProvider);

      state = state.copyWith(isLoading: false, isPremium: premium);
    } catch (e) {
      debugPrint('PaywallController.restore failed: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final isPremiumProvider = FutureProvider<bool>((ref) async {
  final profile = await ref.watch(myProfileProvider.future);
  final status = (profile.subscriptionStatus ?? 'free').toLowerCase();
  return status == 'premium' || status == 'trial';
});
