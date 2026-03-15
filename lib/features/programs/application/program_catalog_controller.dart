import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/features/programs/data/program_providers.dart';
import 'package:upflow_1/features/programs/data/program_repository.dart';

class ProgramCatalogState {
  const ProgramCatalogState({
    this.items = const [],
    this.category,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.pageSize = 20,
  });

  final List<ProgramRecord> items;
  final String? category;
  final bool isLoadingMore;
  final bool hasMore;
  final int pageSize;

  ProgramCatalogState copyWith(
          {List<ProgramRecord>? items,
          String? category,
          bool? isLoadingMore,
          bool? hasMore,
          int? pageSize}) =>
      ProgramCatalogState(
        items: items ?? this.items,
        category: category ?? this.category,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        hasMore: hasMore ?? this.hasMore,
        pageSize: pageSize ?? this.pageSize,
      );
}

final programCatalogControllerProvider =
    AsyncNotifierProvider<ProgramCatalogController, ProgramCatalogState>(
        ProgramCatalogController.new);

class ProgramCatalogController extends AsyncNotifier<ProgramCatalogState> {
  @override
  Future<ProgramCatalogState> build() async {
    final repo = ref.watch(programRepositoryProvider);
    final first = await repo.fetchList(offset: 0, limit: 20);
    return ProgramCatalogState(items: first, hasMore: first.length >= 20);
  }

  Future<void> setCategory(String? category) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.watch(programRepositoryProvider);
      final list = await repo.fetchList(category: category, offset: 0, limit: 20);
      return ProgramCatalogState(items: list, category: category, hasMore: list.length >= 20);
    });
  }

  Future<void> loadMore() async {
    final cur = state.asData?.value;
    if (cur == null) return;
    if (cur.isLoadingMore || !cur.hasMore) return;

    state = AsyncData(cur.copyWith(isLoadingMore: true));

    try {
      final repo = ref.watch(programRepositoryProvider);
      final next = await repo.fetchList(
          category: cur.category, offset: cur.items.length, limit: cur.pageSize);
      final merged = [...cur.items, ...next];
      final hasMore = next.length >= cur.pageSize;
      state = AsyncData(cur.copyWith(items: merged, isLoadingMore: false, hasMore: hasMore));
    } catch (e) {
      debugPrint('ProgramCatalogController.loadMore failed: $e');
      state = AsyncData(cur.copyWith(isLoadingMore: false, hasMore: false));
    }
  }
}
