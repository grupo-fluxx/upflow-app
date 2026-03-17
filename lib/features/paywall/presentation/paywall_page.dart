import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/analytics/analytics_events.dart';
import 'package:upflow_1/core/analytics/analytics_providers.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/paywall/data/paywall_models.dart';
import 'package:upflow_1/theme.dart';
import 'package:upflow_1/features/paywall/data/paywall_providers.dart';

class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key});

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  void _onPurchaseSuccess() {
    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go(AppRoutePaths.tabsHome);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(analyticsServiceProvider).capture(AnalyticsEvents.paywallViewed);
      ref.read(paywallControllerProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(paywallControllerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            onPressed: () => context.pop(),
            icon: Icon(Icons.close_rounded, color: cs.onSurface)),
        title: Text('Premium', style: text.titleMedium?.copyWith(color: cs.onSurface)),
        actions: [
          TextButton(
            onPressed: state.isLoading
                ? null
                : () async {
                    final ok =
                        await ref.read(paywallControllerProvider.notifier).restore();
                    if (!mounted) return;
                    if (ok) _onPurchaseSuccess();
                  },
            child: Text('Restaurar',
                style: TextStyle(
                    color: state.isLoading ? cs.onSurfaceVariant : cs.primary,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  // Hero card.
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                        gradient: AppBrandColors.heroGradient(cs),
                        borderRadius: BorderRadius.circular(AppRadius.xl)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Desbloqueie trilhas avançadas',
                            style: text.titleLarge?.copyWith(color: cs.onPrimary)),
                        const SizedBox(height: 8),
                        Text(
                            'A assinatura Premium libera programas completos, recomendações mais certeiras e progresso sem limites.',
                            style: text.bodyMedium?.copyWith(
                                color: cs.onPrimary.withValues(alpha: 0.92), height: 1.45)),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: const [
                            _BenefitPill(
                                icon: Icons.workspace_premium_rounded, label: 'Programas'),
                            _BenefitPill(icon: Icons.insights_rounded, label: 'Insights'),
                            _BenefitPill(icon: Icons.lock_open_rounded, label: 'Acesso total'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Error banner.
                  if (state.error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: cs.surface,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9))),
                      child: Text(
                          'Não foi possível carregar as ofertas agora. ${kDebugMode ? state.error : ''}',
                          style:
                              text.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Plan cards.
                  if (state.isPremium)
                    _PremiumBadge(onContinue: _onPurchaseSuccess)
                  else if (state.plans.isNotEmpty) ...[
                    Text('Escolha seu plano',
                        style: text.titleMedium?.copyWith(color: cs.onSurface)),
                    const SizedBox(height: 12),
                    for (var i = 0; i < state.plans.length; i++) ...[
                      _PlanCard(
                        plan: state.plans[i],
                        isSelected: i == state.selectedPlanIndex,
                        onTap: state.isLoading
                            ? null
                            : () =>
                                ref.read(paywallControllerProvider.notifier).selectPlan(i),
                      ),
                      if (i < state.plans.length - 1) const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 14),
                    _BenefitRow(icon: Icons.all_inclusive_rounded, text: 'Acesso a todos os programas de assinatura'),
                    const SizedBox(height: 8),
                    _BenefitRow(icon: Icons.auto_awesome_rounded, text: 'Sessões novas ao longo do tempo'),
                    const SizedBox(height: 8),
                    _BenefitRow(icon: Icons.cancel_rounded, text: 'Cancele a qualquer momento'),
                  ] else if (state.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              ),
            ),

            // Bottom CTA.
            if (!state.isPremium && state.plans.isNotEmpty)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: BoxDecoration(
                  color: cs.surface,
                  border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3))),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: kIsWeb
                          ? OutlinedButton.icon(
                              onPressed: null,
                              icon: Icon(Icons.phone_android_rounded,
                                  color: cs.onSurfaceVariant),
                              label: Text('Assine pelo app iOS ou Android',
                                  style: TextStyle(color: cs.onSurfaceVariant)),
                            )
                          : FilledButton(
                              onPressed: state.isLoading
                                  ? null
                                  : () async {
                                      final ok = await ref
                                          .read(paywallControllerProvider.notifier)
                                          .purchaseSelected();
                                      if (!mounted) return;
                                      if (ok) _onPurchaseSuccess();
                                    },
                              child: state.isLoading
                                  ? SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2.5, color: cs.onPrimary))
                                  : Text(
                                      _ctaLabel(state),
                                      style: text.titleSmall?.copyWith(
                                          color: cs.onPrimary, fontWeight: FontWeight.w700),
                                    ),
                            ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ao assinar, você concorda com os termos de uso e a política de privacidade. '
                      'Renovação automática. Cancele nas configurações da loja.',
                      textAlign: TextAlign.center,
                      style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _ctaLabel(PaywallState state) {
    final plan = state.selectedPlan;
    if (plan == null) return 'Assinar agora';
    return 'Assinar ${plan.label} • ${plan.priceString}';
  }
}

// ---------------------------------------------------------------------------
// Plan selection card
// ---------------------------------------------------------------------------

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.isSelected, this.onTap});

  final PaywallPlan plan;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? cs.primaryContainer.withValues(alpha: 0.35) : cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? cs.primary : cs.outlineVariant.withValues(alpha: 0.6),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Radio indicator.
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? cs.primary : cs.onSurfaceVariant,
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Label + subtitle.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(plan.label,
                          style: text.titleSmall?.copyWith(
                              color: cs.onSurface, fontWeight: FontWeight.w700)),
                      if (plan.savingsPercent != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: cs.tertiary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text('-${plan.savingsPercent}%',
                              style: text.labelSmall?.copyWith(
                                  color: cs.onTertiary, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ],
                  ),
                  if (plan.monthlyPriceString != null) ...[
                    const SizedBox(height: 2),
                    Text(plan.monthlyPriceString!,
                        style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                ],
              ),
            ),
            // Price.
            Text(plan.priceString,
                style:
                    text.titleSmall?.copyWith(color: cs.onSurface, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Benefit row
// ---------------------------------------------------------------------------

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: cs.primary),
        const SizedBox(width: 10),
        Expanded(
            child: Text(text,
                style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4))),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Already premium badge
// ---------------------------------------------------------------------------

class _PremiumBadge extends StatelessWidget {
  const _PremiumBadge({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: cs.primary.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Icon(Icons.verified_rounded, color: cs.primary, size: 48),
          const SizedBox(height: 12),
          Text('Você já é Premium!',
              style: text.titleMedium
                  ?.copyWith(color: cs.onSurface, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: onContinue,
              child: Text('Continuar', style: TextStyle(color: cs.onPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Benefit pill (hero card)
// ---------------------------------------------------------------------------

class _BenefitPill extends StatelessWidget {
  const _BenefitPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.onPrimary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.onPrimary.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: cs.onPrimary),
          const SizedBox(width: 8),
          Text(label,
              style:
                  text.labelLarge?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
