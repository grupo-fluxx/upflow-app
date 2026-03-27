import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/session/data/session_providers.dart';
import 'package:upflow_1/features/session/data/session_repository.dart';
import 'package:upflow_1/theme.dart';

final _mindSearchQueryProvider =
    NotifierProvider<_MindSearchQueryNotifier, String>(_MindSearchQueryNotifier.new);

class _MindSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;

  void clear() => state = '';
}

/// Index “leve” para busca local. A ideia é carregar um conjunto razoável e filtrar no client
/// sem round-trips a cada tecla.
final _mindSearchIndexProvider = FutureProvider<List<SessionRecord>>((ref) async {
  // Mantemos o index em um tamanho controlado para não estourar payload.
  // (Se o catálogo crescer muito, a Fase 6.5 pode evoluir para search server-side.)
  return ref
      .watch(sessionRepositoryProvider)
      .fetchList(type: 'meditation', orderBy: 'play_count', descending: true, limit: 200);
});

final _mindPopularProvider = FutureProvider<List<SessionRecord>>((ref) async {
  return ref
      .watch(sessionRepositoryProvider)
      .fetchList(type: 'meditation', orderBy: 'play_count', descending: true, limit: 20);
});

final _mindByCategoryProvider =
    FutureProvider.family<List<SessionRecord>, String>((ref, tag) async {
  return ref
      .watch(sessionRepositoryProvider)
      .fetchList(tag: tag, orderBy: 'play_count', descending: true, limit: 20);
});

class MindPage extends ConsumerWidget {
  const MindPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final query = ref.watch(_mindSearchQueryProvider);

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mente', style: text.titleLarge?.copyWith(color: cs.onSurface)),
                  const SizedBox(height: 4),
                  Text('Respiração, presença e clareza — do seu jeito.',
                      style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.3)),
                  const SizedBox(height: 14),
                  const _MindHeroCard(),
                  const SizedBox(height: 14),
                  const _MindSearchField(),
                ],
              ),
            ),
          ),
          if (query.trim().isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              sliver: SliverToBoxAdapter(child: _SearchMeta(query: query.trim())),
            ),
            const _MindSearchResults(),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                  child: _SectionTitle(
                      title: 'Por situação',
                      subtitle: 'Sugestões rápidas para o que você está sentindo')),
            ),
          ] else ...[
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
              sliver: SliverToBoxAdapter(
                  child: _SectionTitle(
                      title: 'Por situação',
                      subtitle: 'Escolha uma intenção e encontre a sessão certa')),
            ),
          ],
          const _MindCategoryGrid(),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
            sliver: SliverToBoxAdapter(
                child: _SectionTitle(
                    title: 'Populares',
                    subtitle: 'O que mais está funcionando para outras pessoas')),
          ),
          const _MindPopularList(),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}

class _MindHeroCard extends StatelessWidget {
  const _MindHeroCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          gradient: AppBrandColors.mindGradient(cs),
          borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18)),
            child: const Icon(Icons.self_improvement_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1 minuto já muda o dia',
                    style: text.titleSmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 2),
                Text('Encontre uma prática curta para ansiedade, foco ou presença.',
                    style: text.bodySmall
                        ?.copyWith(color: Colors.white.withValues(alpha: 0.88), height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MindSearchField extends ConsumerStatefulWidget {
  const _MindSearchField();

  @override
  ConsumerState<_MindSearchField> createState() => _MindSearchFieldState();
}

class _MindSearchFieldState extends ConsumerState<_MindSearchField> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      ref.read(_mindSearchQueryProvider.notifier).setQuery(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return TextField(
      controller: _controller,
      onChanged: _setQuery,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Buscar meditações…',
        prefixIcon: Icon(Icons.search_rounded, color: cs.onSurfaceVariant),
        suffixIcon: Consumer(
          builder: (context, ref, _) {
            final q = ref.watch(_mindSearchQueryProvider);
            if (q.trim().isEmpty) return const SizedBox.shrink();
            return IconButton(
              tooltip: 'Limpar',
              onPressed: () {
                _controller.clear();
                ref.read(_mindSearchQueryProvider.notifier).clear();
                FocusScope.of(context).unfocus();
              },
              icon: Icon(Icons.close_rounded, color: cs.onSurfaceVariant),
            );
          },
        ),
      ),
    );
  }
}

class _SearchMeta extends StatelessWidget {
  const _SearchMeta({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7))),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.tune_rounded, color: cs.onSurfaceVariant, size: 16),
              const SizedBox(width: 8),
              Text('Resultados para “$query”',
                  style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}

class _MindSearchResults extends ConsumerWidget {
  const _MindSearchResults();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final query = ref.watch(_mindSearchQueryProvider).trim().toLowerCase();
    final indexAsync = ref.watch(_mindSearchIndexProvider);

    return indexAsync.when(
      loading: () => const SliverToBoxAdapter(
          child: Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()))),
      error: (e, _) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7))),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: cs.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                    child: Text('Não foi possível buscar agora.',
                        style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
              ],
            ),
          ),
        ),
      ),
      data: (index) {
        final results = index
            .where((s) {
              final hay =
                  '${s.title} ${s.description ?? ''} ${s.narrator ?? ''} ${s.category ?? ''}'
                      .toLowerCase();
              return hay.contains(query);
            })
            .take(24)
            .toList(growable: false);

        if (results.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7))),
                child: Row(
                  children: [
                    Icon(Icons.search_off_rounded, color: cs.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text('Nada encontrado — tente outro termo.',
                            style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
                  ],
                ),
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          sliver: SliverList.separated(
            itemCount: results.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) => _MindSessionListTile(session: results[i]),
          ),
        );
      },
    );
  }
}

class _MindCategoryGrid extends StatelessWidget {
  const _MindCategoryGrid();

  static const List<_MindCategory> _categories = [
    _MindCategory(
        key: 'ansiedade',
        title: 'Ansiedade',
        subtitle: 'Acalmar e regular',
        icon: Icons.spa_rounded),
    _MindCategory(
        key: 'respiracao',
        title: 'Respiração',
        subtitle: 'Ritmo e clareza',
        icon: Icons.air_rounded),
    _MindCategory(
        key: 'foco',
        title: 'Foco',
        subtitle: 'Entrar no fluxo',
        icon: Icons.center_focus_strong_rounded),
    _MindCategory(
        key: 'estresse', title: 'Estresse', subtitle: 'Soltar tensão', icon: Icons.bolt_rounded),
    _MindCategory(
        key: 'sono',
        title: 'Pré-sono',
        subtitle: 'Desligar a mente',
        icon: Icons.nights_stay_rounded),
    _MindCategory(
        key: 'autocompaixao',
        title: 'Autocompaixão',
        subtitle: 'Ser gentil',
        icon: Icons.favorite_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.22),
        itemCount: _categories.length,
        itemBuilder: (context, i) => _MindCategoryCard(category: _categories[i]),
      ),
    );
  }
}

class _MindCategoryCard extends ConsumerWidget {
  const _MindCategoryCard({required this.category});

  final _MindCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final itemsAsync = ref.watch(_mindByCategoryProvider(category.key));

    return InkWell(
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () {
        if (itemsAsync.isLoading) return;
        final items = itemsAsync.asData?.value;
        if (items == null || items.isEmpty) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: Text('Nenhuma sessão disponível para ${category.title} ainda.'),
              duration: const Duration(seconds: 2),
            ));
          return;
        }
        _MindCategoryPickerSheet.show(context, title: category.title, items: items);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.8))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                      color: cs.primaryContainer, borderRadius: BorderRadius.circular(16)),
                  child: Icon(category.icon, color: cs.primary, size: 18),
                ),
                const Spacer(),
                itemsAsync.when(
                  data: (items) => _CountPill(count: items.length),
                  loading: () => Container(
                      width: 38,
                      height: 20,
                      decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)))),
                  error: (_, __) =>
                      Icon(Icons.warning_amber_rounded, color: cs.onSurfaceVariant, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(category.title, style: text.titleSmall?.copyWith(color: cs.onSurface)),
            const SizedBox(height: 4),
            Text(category.subtitle,
                style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.25)),
            const Spacer(),
            Row(
              children: [
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                const SizedBox(width: 6),
                Text('Abrir', style: text.labelLarge?.copyWith(color: cs.onSurface)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6))),
      child: Text('$count', style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
    );
  }
}

class _MindPopularList extends ConsumerWidget {
  const _MindPopularList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final async = ref.watch(_mindPopularProvider);

    return async.when(
      loading: () => const SliverToBoxAdapter(
          child: Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()))),
      error: (e, _) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7))),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: cs.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                    child: Text('Não foi possível carregar agora.',
                        style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
              ],
            ),
          ),
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7))),
                child: Row(
                  children: [
                    Icon(Icons.inbox_rounded, color: cs.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text('Sem conteúdo ainda.',
                            style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
                  ],
                ),
              ),
            ),
          );
        }

        final top = items.take(10).toList(growable: false);

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          sliver: SliverList.separated(
            itemCount: top.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) =>
                _MindSessionListTile(session: top[i], leadingIcon: Icons.trending_up_rounded),
          ),
        );
      },
    );
  }
}

class _MindSessionListTile extends StatelessWidget {
  const _MindSessionListTile({required this.session, this.leadingIcon});

  final SessionRecord session;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final minutes = (session.durationSeconds / 60).round();
    final category = (session.category ?? '').trim();

    return InkWell(
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () => context.push(AppRoutePaths.session.replaceFirst(':id', session.id)),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.8))),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: cs.primaryContainer, borderRadius: BorderRadius.circular(18)),
              child:
                  Icon(leadingIcon ?? Icons.self_improvement_rounded, color: cs.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(color: cs.onSurface)),
                  const SizedBox(height: 3),
                  Text(
                    '${minutes}min • ${session.narrator?.isNotEmpty == true ? session.narrator! : 'Guia'}${category.isNotEmpty ? ' • $category' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(Icons.play_circle_fill_rounded, color: cs.primary, size: 22),
          ],
        ),
      ),
    );
  }
}

class _MindCategoryPickerSheet extends StatelessWidget {
  const _MindCategoryPickerSheet({required this.title, required this.items});

  final String title;
  final List<SessionRecord> items;

  static Future<void> show(BuildContext context,
      {required String title, required List<SessionRecord> items}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => _MindCategoryPickerSheet(title: title, items: items),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final top = items.take(20).toList(growable: false);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text(title, style: text.titleMedium?.copyWith(color: cs.onSurface))),
                IconButton(
                  onPressed: () => context.pop(),
                  icon: Icon(Icons.close_rounded, color: cs.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: top.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) => _MindSessionListTile(session: top[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleMedium?.copyWith(color: cs.onSurface)),
        const SizedBox(height: 4),
        Text(subtitle, style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.3)),
      ],
    );
  }
}

class _MindCategory {
  const _MindCategory(
      {required this.key, required this.title, required this.subtitle, required this.icon});

  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
}
