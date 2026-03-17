import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Representa um plano disponível para compra (mensal ou anual).
@immutable
class PaywallPlan {
  const PaywallPlan({
    required this.id,
    required this.label,
    required this.priceString,
    this.package,
    this.monthlyPriceString,
    this.savingsPercent,
  });

  /// Identificador do package type (e.g. 'monthly', 'annual').
  final String id;

  /// Display label (e.g. 'Mensal', 'Anual').
  final String label;

  /// Preço formatado pela store (e.g. 'R\$ 19,90').
  final String priceString;

  /// Preço mensal equivalente (para plano anual, ex: 'R\$ 9,90/mês').
  final String? monthlyPriceString;

  /// Percentual de economia vs mensal (e.g. 50).
  final int? savingsPercent;

  /// RevenueCat package para efetuar a compra (null em preview/web).
  final Package? package;

  /// Se o plano é comprável (tem package nativo associado).
  bool get canPurchase => package != null;
}

@immutable
class PaywallState {
  const PaywallState({
    required this.isLoading,
    required this.isPremium,
    this.plans = const [],
    this.selectedPlanIndex = 0,
    this.error,
  });

  final bool isLoading;
  final bool isPremium;
  final List<PaywallPlan> plans;
  final int selectedPlanIndex;
  final String? error;

  PaywallPlan? get selectedPlan =>
      plans.isNotEmpty && selectedPlanIndex < plans.length ? plans[selectedPlanIndex] : null;

  PaywallState copyWith({
    bool? isLoading,
    bool? isPremium,
    List<PaywallPlan>? plans,
    int? selectedPlanIndex,
    String? error,
  }) =>
      PaywallState(
        isLoading: isLoading ?? this.isLoading,
        isPremium: isPremium ?? this.isPremium,
        plans: plans ?? this.plans,
        selectedPlanIndex: selectedPlanIndex ?? this.selectedPlanIndex,
        error: error,
      );

  static const loading = PaywallState(isLoading: true, isPremium: false);
}
