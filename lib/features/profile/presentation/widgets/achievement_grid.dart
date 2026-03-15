import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:upflow_1/features/profile/data/profile_repository.dart';
import 'package:upflow_1/theme.dart';

class AchievementGrid extends StatelessWidget {
  const AchievementGrid({super.key, required this.items});

  final List<AchievementRecord> items;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.95),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final a = items[i];
        final locked = !a.isUnlocked;
        return InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => _showAchievementDetails(context, a),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: locked ? cs.surfaceContainerHighest.withValues(alpha: 0.65) : cs.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: locked ? 0.6 : 0.95)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(locked ? '🔒' : a.emoji, style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 8),
                Text(a.title,
                    style: text.labelSmall?.copyWith(
                        color: locked
                            ? cs.onSurfaceVariant.withValues(alpha: 0.75)
                            : cs.onSurfaceVariant),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAchievementDetails(BuildContext context, AchievementRecord a) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
              left: 16, right: 16, bottom: 16 + MediaQuery.of(context).padding.bottom, top: 12),
          child: Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.9)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(a.isUnlocked ? a.emoji : '🔒', style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 10),
                    Expanded(
                        child:
                            Text(a.title, style: text.titleMedium?.copyWith(color: cs.onSurface))),
                  ],
                ),
                const SizedBox(height: 10),
                Text(a.description, style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                if (a.unlockedAt != null) ...[
                  const SizedBox(height: 10),
                  Text('Desbloqueado em ${_formatDate(a.unlockedAt!)}',
                      style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.pop(),
                    child: Text('Fechar', style: TextStyle(color: cs.onPrimary)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime dt) {
    final d = dt.toLocal();
    return '${_two(d.day)}/${_two(d.month)}/${d.year}';
  }

  String _two(int v) => v < 10 ? '0$v' : '$v';
}
