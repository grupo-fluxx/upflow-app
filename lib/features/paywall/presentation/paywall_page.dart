import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/analytics/analytics_events.dart';
import 'package:upflow_1/core/analytics/analytics_providers.dart';
import 'package:upflow_1/theme.dart';
import 'package:upflow_1/features/paywall/data/paywall_providers.dart';
import 'package:url_launcher/url_launcher.dart';

class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key});

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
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
            onPressed: () => context.pop(), icon: Icon(Icons.close_rounded, color: cs.onSurface)),
        title: Text('Premium', style: text.titleMedium?.copyWith(color: cs.onSurface)),
        actions: [
          TextButton(
            onPressed: state.isLoading
                ? null
                : () async {
                    await ref.read(paywallControllerProvider.notifier).restore();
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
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
                      style: text.bodyMedium
                          ?.copyWith(color: cs.onPrimary.withValues(alpha: 0.92), height: 1.45)),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: const [
                      _BenefitPill(icon: Icons.workspace_premium_rounded, label: 'Programas'),
                      _BenefitPill(icon: Icons.insights_rounded, label: 'Insights'),
                      _BenefitPill(icon: Icons.lock_open_rounded, label: 'Acesso total'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (state.error != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9))),
                child: Text(
                    'Não foi possível carregar as ofertas agora. ${kDebugMode ? state.error : ''}',
                    style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
              ),
              const SizedBox(height: 10),
            ],
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                          child: Text('Plano Premium',
                              style: text.titleMedium?.copyWith(color: cs.onSurface))),
                      if (state.priceLabel != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                              color: cs.primaryContainer, borderRadius: BorderRadius.circular(999)),
                          child: Text(state.priceLabel!,
                              style: text.labelLarge?.copyWith(
                                  color: cs.onPrimaryContainer, fontWeight: FontWeight.w800)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                      '• Acesso a todos os programas de assinatura\n• Sessões novas ao longo do tempo\n• Suporte a compras/restauração',
                      style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.5)),
                  const SizedBox(height: 14),
                  if (state.isPremium)
                    FilledButton.icon(
                      onPressed: () => context.pop(true),
                      icon: Icon(Icons.verified_rounded, color: cs.onPrimary),
                      label: Text('Você já é Premium', style: TextStyle(color: cs.onPrimary)),
                    )
                  else
                    FilledButton.icon(
                      onPressed: state.isLoading
                          ? null
                          : () async {
                              if (kIsWeb) {
                                await _openHotmart();
                                return;
                              }
                              await ref.read(paywallControllerProvider.notifier).purchasePrimary();
                              if (!mounted) return;
                              final after = ref.read(paywallControllerProvider);
                              if (after.isPremium) context.pop(true);
                            },
                      icon: Icon(Icons.auto_awesome_rounded, color: cs.onPrimary),
                      label: Text(state.isLoading ? 'Carregando...' : 'Assinar agora',
                          style: TextStyle(color: cs.onPrimary)),
                    ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: state.isLoading
                        ? null
                        : () async {
                            if (kIsWeb) {
                              await _openHotmart();
                              return;
                            }
                            await ref.read(paywallControllerProvider.notifier).restore();
                          },
                    icon: Icon(Icons.restore_rounded, color: cs.primary),
                    label: Text('Já comprei • Restaurar', style: TextStyle(color: cs.onSurface)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Ao assinar, você concorda com os termos da loja. Na Fase 12 vamos adicionar termos e consentimento completos (LGPD).',
              style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openHotmart() async {
    // Placeholder para Fase 9 (Hotmart Web). Você pode setar a URL via env var.
    const urlRaw = String.fromEnvironment('HOTMART_PAYWALL_URL', defaultValue: '');
    if (urlRaw.isEmpty) return;
    final uri = Uri.tryParse(urlRaw);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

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
              style: text.labelLarge?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
