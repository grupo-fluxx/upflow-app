import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/programs/application/program_catalog_controller.dart';
import 'package:upflow_1/features/programs/data/program_providers.dart';
import 'package:upflow_1/features/programs/data/program_repository.dart';
import 'package:upflow_1/theme.dart';

class ProgramsPage extends ConsumerStatefulWidget {
  const ProgramsPage({super.key});

  @override
  ConsumerState<ProgramsPage> createState() => _ProgramsPageState();
}

class _ProgramsPageState extends ConsumerState<ProgramsPage> {
  final _scrollController = ScrollController();

  static const _categories = <String, String>{
    'ansiedade': 'Ansiedade',
    'sono': 'Sono',
    'foco': 'Foco',
    'autoconhecimento': 'Autoconhecimento',
  };

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final pos = _scrollController.position;
      if (!pos.hasPixels) return;
      if (pos.pixels >= pos.maxScrollExtent - 420) {
        ref.read(programCatalogControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final featuredAsync = ref.watch(featuredProgramsProvider);
    final catalogAsync = ref.watch(programCatalogControllerProvider);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(featuredProgramsProvider);
          ref.invalidate(programCatalogControllerProvider);
          await ref.read(programCatalogControllerProvider.future);
        },
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          children: [
            _ProgramsHeroCard(),
            const SizedBox(height: 16),
            Text('Categorias', style: text.titleMedium?.copyWith(color: cs.onSurface)),
            const SizedBox(height: 10),
            _ProgramCategoryChips(
              categories: _categories,
              onSelected: (key) {
                final cat = key == null ? null : key;
                ref.read(programCatalogControllerProvider.notifier).setCategory(cat);
              },
            ),
            const SizedBox(height: 18),
            Text('Destaques', style: text.titleMedium?.copyWith(color: cs.onSurface)),
            const SizedBox(height: 10),
            featuredAsync.when(
              loading: () =>
                  const SizedBox(height: 170, child: Center(child: CircularProgressIndicator())),
              error: (e, st) => _InlineError(
                  message: 'Não foi possível carregar destaques.',
                  details: e.toString(),
                  onRetry: () => ref.invalidate(featuredProgramsProvider)),
              data: (items) {
                if (items.isEmpty) {
                  return Text('Nenhum programa em destaque ainda.',
                      style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant));
                }
                return SizedBox(
                  height: 176,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => ProgramFeatureCard(
                      program: items[i],
                      onTap: () =>
                          context.push(AppRoutePaths.program.replaceFirst(':id', items[i].id)),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 22),
            catalogAsync.when(
              loading: () => const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Center(child: CircularProgressIndicator())),
              error: (e, st) => _InlineError(
                  message: 'Não foi possível carregar programas.',
                  details: e.toString(),
                  onRetry: () => ref.invalidate(programCatalogControllerProvider)),
              data: (state) {
                final heading = state.category == null
                    ? 'Todos os programas'
                    : 'Programas • ${_categories[state.category] ?? state.category}';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(heading, style: text.titleMedium?.copyWith(color: cs.onSurface)),
                    const SizedBox(height: 10),
                    ...state.items.map((p) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ProgramListCard(
                            program: p,
                            onTap: () =>
                                context.push(AppRoutePaths.program.replaceFirst(':id', p.id)),
                          ),
                        )),
                    if (state.isLoadingMore)
                      const Padding(
                          padding: EdgeInsets.only(top: 6, bottom: 8),
                          child: Center(child: CircularProgressIndicator())),
                    if (!state.hasMore && state.items.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('Fim da lista.',
                            style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                      ),
                    if (state.items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text('Nenhum programa encontrado nessa categoria.',
                            style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgramsHeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: AppBrandColors.heroGradient(cs),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Trilhas avançadas', style: text.titleLarge?.copyWith(color: cs.onPrimary)),
                const SizedBox(height: 8),
                Text(
                    'Programas temáticos para ir além do básico — com sequência, consistência e progresso.',
                    style: text.bodyMedium
                        ?.copyWith(color: cs.onPrimary.withValues(alpha: 0.9), height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
                color: cs.onPrimary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18)),
            child: Icon(Icons.auto_graph_rounded, color: cs.onPrimary, size: 28),
          ),
        ],
      ),
    );
  }
}

class _ProgramCategoryChips extends StatefulWidget {
  const _ProgramCategoryChips({required this.categories, required this.onSelected});

  final Map<String, String> categories;
  final void Function(String? key) onSelected;

  @override
  State<_ProgramCategoryChips> createState() => _ProgramCategoryChipsState();
}

class _ProgramCategoryChipsState extends State<_ProgramCategoryChips> {
  String? selected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        ChoiceChip(
          label: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text('Tudo',
                style: text.labelLarge?.copyWith(
                    color: selected == null ? cs.onPrimaryContainer : cs.onSurfaceVariant)),
          ),
          selected: selected == null,
          onSelected: (_) {
            setState(() => selected = null);
            widget.onSelected(null);
          },
          selectedColor: cs.primaryContainer,
          backgroundColor: cs.surface,
          side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.9)),
          showCheckmark: false,
        ),
        for (final entry in widget.categories.entries)
          ChoiceChip(
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(entry.value,
                  style: text.labelLarge?.copyWith(
                      color: selected == entry.key ? cs.onPrimaryContainer : cs.onSurfaceVariant)),
            ),
            selected: selected == entry.key,
            onSelected: (_) {
              setState(() => selected = entry.key);
              widget.onSelected(entry.key);
            },
            selectedColor: cs.primaryContainer,
            backgroundColor: cs.surface,
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.9)),
            showCheckmark: false,
          ),
      ],
    );
  }
}

class ProgramFeatureCard extends StatelessWidget {
  const ProgramFeatureCard({super.key, required this.program, required this.onTap});

  final ProgramRecord program;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.85)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [cs.primaryContainer, cs.surfaceContainerHighest]),
                ),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(program.methodPillar ?? 'Método',
                        style: text.labelLarge?.copyWith(color: cs.onPrimaryContainer)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(program.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(color: cs.onSurface)),
            const SizedBox(height: 4),
            Text(program.subtitle ?? _metaLine(program),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            _AccessPill(accessType: program.accessType, priceLabel: program.priceLabel),
          ],
        ),
      ),
    );
  }
}

class ProgramListCard extends StatelessWidget {
  const ProgramListCard({super.key, required this.program, required this.onTap});

  final ProgramRecord program;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.85)),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [cs.primaryContainer, cs.surfaceContainerHighest]),
              ),
              child: Icon(Icons.map_rounded, color: cs.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(program.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(color: cs.onSurface)),
                  const SizedBox(height: 4),
                  Text(_metaLine(program),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  _AccessPill(accessType: program.accessType, priceLabel: program.priceLabel),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(Icons.chevron_right_rounded, color: cs.outline),
          ],
        ),
      ),
    );
  }
}

String _metaLine(ProgramRecord p) {
  final days = p.durationDays;
  final sessions = p.totalSessions;
  final difficulty = p.difficulty;

  final parts = <String>[];
  if (days != null && days > 0) parts.add('$days dias');
  if (sessions != null && sessions > 0) parts.add('$sessions sessões');
  if ((difficulty ?? '').isNotEmpty) parts.add(difficulty!);
  return parts.isEmpty ? 'Programa' : parts.join(' • ');
}

class _AccessPill extends StatelessWidget {
  const _AccessPill({required this.accessType, required this.priceLabel});

  final String accessType;
  final String priceLabel;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final isPaid = accessType == 'paid';
    final bg = isPaid ? cs.tertiaryContainer : cs.primaryContainer;
    final fg = isPaid ? cs.onTertiaryContainer : cs.onPrimaryContainer;

    final label = isPaid
        ? (priceLabel.isEmpty ? 'Compra avulsa' : 'Compra avulsa • $priceLabel')
        : 'Incluído na assinatura';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: text.labelSmall?.copyWith(color: fg)),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.details, required this.onRetry});

  final String message;
  final String details;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.85))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: text.titleSmall?.copyWith(color: cs.onSurface)),
          const SizedBox(height: 6),
          Text(details, style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onRetry,
            child: Text('Tentar novamente', style: TextStyle(color: cs.onSurface)),
          ),
        ],
      ),
    );
  }
}
