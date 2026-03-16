import 'package:flutter_test/flutter_test.dart';
import 'package:upflow_1/features/paywall/data/paywall_models.dart';

void main() {
  group('PaywallState', () {
    test('loading factory creates correct initial state', () {
      const state = PaywallState.loading;
      expect(state.isLoading, isTrue);
      expect(state.isPremium, isFalse);
      expect(state.priceLabel, isNull);
      expect(state.error, isNull);
    });

    test('constructor creates state with all fields', () {
      const state = PaywallState(
        isLoading: false,
        isPremium: true,
        priceLabel: 'R\$ 29,90/mês',
        error: null,
      );
      expect(state.isLoading, isFalse);
      expect(state.isPremium, isTrue);
      expect(state.priceLabel, 'R\$ 29,90/mês');
      expect(state.error, isNull);
    });

    test('copyWith updates only specified fields', () {
      const original = PaywallState(isLoading: true, isPremium: false);

      final updated = original.copyWith(isLoading: false, isPremium: true);
      expect(updated.isLoading, isFalse);
      expect(updated.isPremium, isTrue);
    });

    test('copyWith preserves unspecified fields', () {
      const original = PaywallState(
        isLoading: false,
        isPremium: true,
        priceLabel: 'R\$ 9,90',
      );

      final updated = original.copyWith(isLoading: true);
      expect(updated.isLoading, isTrue);
      expect(updated.isPremium, isTrue);
      expect(updated.priceLabel, 'R\$ 9,90');
    });

    test('copyWith with error replaces previous error', () {
      const original = PaywallState(
        isLoading: false,
        isPremium: false,
        error: 'old error',
      );

      final updated = original.copyWith(error: 'new error');
      expect(updated.error, 'new error');
    });

    test('copyWith with null error clears error', () {
      const original = PaywallState(
        isLoading: false,
        isPremium: false,
        error: 'some error',
      );

      final updated = original.copyWith(error: null);
      expect(updated.error, isNull);
    });
  });
}
