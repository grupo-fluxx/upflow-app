import 'package:flutter/foundation.dart';

@immutable
class PaywallState {
  const PaywallState(
      {required this.isLoading, required this.isPremium, this.priceLabel, this.error});

  final bool isLoading;
  final bool isPremium;
  final String? priceLabel;
  final String? error;

  PaywallState copyWith({bool? isLoading, bool? isPremium, String? priceLabel, String? error}) =>
      PaywallState(
          isLoading: isLoading ?? this.isLoading,
          isPremium: isPremium ?? this.isPremium,
          priceLabel: priceLabel ?? this.priceLabel,
          error: error);

  static const loading = PaywallState(isLoading: true, isPremium: false);
}
