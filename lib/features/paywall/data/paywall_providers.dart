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

/// Marca o perfil como premium no servidor imediatamente após compra no RevenueCat,
/// sem esperar o webhook (que pode demorar segundos).
Future<void> _markPremiumOnServer(String userId) async {
  try {
    await SupabaseConfig.client.from('profiles').update({
      'subscription_status': 'premium',
      'subscription_provider': 'revenuecat',
    }).eq('id', userId);
  } catch (e) {
    debugPrint('_markPremiumOnServer failed (webhook will retry): $e');
  }
}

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
      final profile = await ref.read(myProfileProvider.future);
      final subscriptionStatus = (profile.subscriptionStatus ?? '').toLowerCase();
      final serverPremium = subscriptionStatus == 'premium' || subscriptionStatus == 'trial';

      final rc = ref.read(revenueCatServiceProvider);
      await rc.ensureConfigured(appUserId: user.id);

      List<PaywallPlan> plans = [];
      bool premium = serverPremium;

      if (!kIsWeb && rc.isConfigured) {
        final info = await rc.getCustomerInfo();
        if (info != null) premium = premium || rc.isPremiumFromCustomerInfo(info);

        final offerings = await rc.getOfferings();
        final current = offerings?.current;
        if (current != null) {
          plans = _buildPlans(current);
        }

        _customerInfoSub?.cancel();
        _customerInfoSub = rc.customerInfoStream.listen(_onCustomerInfoUpdate);
      }

      // Fallback: mostra planos de preview quando RC não está disponível (web/sem offerings).
      if (plans.isEmpty) {
        plans = _previewPlans();
      }

      // Seleciona o plano anual por padrão (se existir).
      final annualIndex = plans.indexWhere((p) => p.id == 'annual');

      state = state.copyWith(
        isLoading: false,
        isPremium: premium,
        plans: plans,
        selectedPlanIndex: annualIndex >= 0 ? annualIndex : 0,
      );
    } catch (e) {
      debugPrint('PaywallController.load failed: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Constrói a lista de planos a partir do offering do RevenueCat.
  List<PaywallPlan> _buildPlans(Offering offering) {
    final packages = offering.availablePackages;
    if (packages.isEmpty) return [];

    // Encontra monthly e annual pelos package types do RC.
    final monthly = packages.cast<Package?>().firstWhere(
        (p) => p!.packageType == PackageType.monthly,
        orElse: () => null);
    final annual = packages.cast<Package?>().firstWhere(
        (p) => p!.packageType == PackageType.annual,
        orElse: () => null);

    final plans = <PaywallPlan>[];
    double? monthlyPrice;

    if (monthly != null) {
      monthlyPrice = monthly.storeProduct.price;
      plans.add(PaywallPlan(
        id: PackageType.monthly.name,
        label: 'Mensal',
        priceString: monthly.storeProduct.priceString,
        package: monthly,
      ));
    }

    if (annual != null) {
      final annualPrice = annual.storeProduct.price;
      final equivalentMonthly = annualPrice / 12;
      int? savings;
      String? monthlyEquiv;

      if (monthlyPrice != null && monthlyPrice > 0) {
        savings = ((1 - (equivalentMonthly / monthlyPrice)) * 100).round();
        // Formata o preço mensal equivalente usando o currency code do produto.
        monthlyEquiv =
            '${annual.storeProduct.currencyCode} ${equivalentMonthly.toStringAsFixed(2)}/mês';
      }

      plans.add(PaywallPlan(
        id: PackageType.annual.name,
        label: 'Anual',
        priceString: annual.storeProduct.priceString,
        monthlyPriceString: monthlyEquiv,
        savingsPercent: savings != null && savings > 0 ? savings : null,
        package: annual,
      ));
    }

    // Se não achou nem monthly nem annual, usa o que tiver.
    if (plans.isEmpty) {
      for (final pkg in packages) {
        plans.add(PaywallPlan(
          id: pkg.packageType.name,
          label: pkg.storeProduct.title,
          priceString: pkg.storeProduct.priceString,
          package: pkg,
        ));
      }
    }

    return plans;
  }

  /// Planos de preview quando RevenueCat não está disponível (web ou sem config).
  /// Os preços reais vêm do RC no dispositivo nativo.
  List<PaywallPlan> _previewPlans() => const [
        PaywallPlan(
          id: 'monthly',
          label: 'Mensal',
          priceString: 'R\$ 19,90/mês',
        ),
        PaywallPlan(
          id: 'annual',
          label: 'Anual',
          priceString: 'R\$ 119,90/ano',
          monthlyPriceString: 'R\$ 9,99/mês',
          savingsPercent: 50,
        ),
      ];

  void selectPlan(int index) {
    if (index >= 0 && index < state.plans.length) {
      state = state.copyWith(selectedPlanIndex: index);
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

  Future<void> refreshPremiumStatus() async {
    final user = SupabaseConfig.auth.currentUser;
    if (user == null) return;

    try {
      ref.invalidate(myProfileProvider);
      final profile = await ref.read(myProfileProvider.future);
      final subscriptionStatus = (profile.subscriptionStatus ?? '').toLowerCase();
      final serverPremium = subscriptionStatus == 'premium' || subscriptionStatus == 'trial';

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

  Future<bool> purchaseSelected() async {
    final user = SupabaseConfig.auth.currentUser;
    if (user == null) return false;

    final plan = state.selectedPlan;
    if (plan == null || !plan.canPurchase) return false;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final rc = ref.read(revenueCatServiceProvider);
      await rc.ensureConfigured(appUserId: user.id);

      final info = await rc.purchase(package: plan.package!);
      final premium = info != null && rc.isPremiumFromCustomerInfo(info);

      if (premium) {
        await _markPremiumOnServer(user.id);
      }

      await ref.read(analyticsServiceProvider).capture(
        AnalyticsEvents.paywallPurchaseSuccess,
        properties: {
          'premium': premium,
          'plan': plan.id,
          'platform': kIsWeb ? 'web' : 'native',
        },
      );

      ref.invalidate(myProfileProvider);

      state = state.copyWith(isLoading: false, isPremium: premium);
      return premium;
    } catch (e) {
      debugPrint('PaywallController.purchaseSelected failed: $e');
      await ref.read(analyticsServiceProvider).capture(
        AnalyticsEvents.paywallPurchaseFailed,
        properties: {'error': e.toString(), 'plan': plan.id, 'platform': kIsWeb ? 'web' : 'native'},
      );
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> restore() async {
    final user = SupabaseConfig.auth.currentUser;
    if (user == null) return false;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final rc = ref.read(revenueCatServiceProvider);
      await rc.ensureConfigured(appUserId: user.id);
      final info = await rc.restorePurchases();
      final premium = info != null && rc.isPremiumFromCustomerInfo(info);

      if (premium) {
        await _markPremiumOnServer(user.id);
      }

      await ref.read(analyticsServiceProvider).capture(
        AnalyticsEvents.paywallRestore,
        properties: {'premium': premium, 'platform': kIsWeb ? 'web' : 'native'},
      );

      ref.invalidate(myProfileProvider);

      state = state.copyWith(isLoading: false, isPremium: premium);
      return premium;
    } catch (e) {
      debugPrint('PaywallController.restore failed: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final isPremiumProvider = FutureProvider<bool>((ref) async {
  final profile = await ref.watch(myProfileProvider.future);
  final status = (profile.subscriptionStatus ?? '').toLowerCase();
  return status == 'premium' || status == 'trial';
});
