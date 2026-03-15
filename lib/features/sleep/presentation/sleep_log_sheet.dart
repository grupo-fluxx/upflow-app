import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upflow_1/features/sleep/data/sleep_providers.dart';
import 'package:upflow_1/supabase/supabase_config.dart';
import 'package:upflow_1/theme.dart';

class SleepLogSheet extends ConsumerStatefulWidget {
  const SleepLogSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const SleepLogSheet(),
      );

  @override
  ConsumerState<SleepLogSheet> createState() => _SleepLogSheetState();
}

class _SleepLogSheetState extends ConsumerState<SleepLogSheet> {
  DateTime _sleepTime = DateTime.now().subtract(const Duration(hours: 8));
  DateTime _wakeTime = DateTime.now();
  int _quality = 3;
  bool _saving = false;

  Future<void> _pickDateTime(
      {required DateTime initial, required ValueChanged<DateTime> onPicked}) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );
    if (date == null || !mounted) return;

    final time =
        await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial));
    if (time == null || !mounted) return;

    onPicked(DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    String fmt(DateTime dt) {
      final tod = TimeOfDay.fromDateTime(dt);
      final hh = tod.hour.toString().padLeft(2, '0');
      final mm = tod.minute.toString().padLeft(2, '0');
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')} • $hh:$mm';
    }

    final viewInsets = MediaQuery.viewInsetsOf(context);
    final size = MediaQuery.sizeOf(context);

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
        ),
        padding: EdgeInsets.fromLTRB(20, 14, 20, 16 + viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: size.height * 0.92),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: cs.outlineVariant, borderRadius: BorderRadius.circular(99)),
                ),
              ),
              const SizedBox(height: 14),
              Text('Registrar noite', style: text.titleMedium?.copyWith(color: cs.onSurface)),
              const SizedBox(height: 6),
              Text('Acompanhe consistência e qualidade do seu sono.',
                  style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4)),
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoTile(
                        icon: Icons.nights_stay_rounded,
                        label: 'Dormiu',
                        value: fmt(_sleepTime),
                        onTap: () => _pickDateTime(
                            initial: _sleepTime, onPicked: (dt) => setState(() => _sleepTime = dt)),
                      ),
                      const SizedBox(height: 10),
                      _InfoTile(
                        icon: Icons.wb_sunny_rounded,
                        label: 'Acordou',
                        value: fmt(_wakeTime),
                        onTap: () => _pickDateTime(
                            initial: _wakeTime, onPicked: (dt) => setState(() => _wakeTime = dt)),
                      ),
                      const SizedBox(height: 16),
                      Text('Qualidade', style: text.titleSmall?.copyWith(color: cs.onSurface)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (var i = 1; i <= 5; i++)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: i == 5 ? 0 : 8),
                                child: InkWell(
                                  splashFactory: NoSplash.splashFactory,
                                  highlightColor: Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => setState(() => _quality = i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    decoration: BoxDecoration(
                                      color: _quality == i
                                          ? cs.primaryContainer
                                          : cs.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                          color: _quality == i
                                              ? cs.primary.withValues(alpha: 0.35)
                                              : cs.outlineVariant.withValues(alpha: 0.7)),
                                    ),
                                    child: Center(
                                        child: Text(i.toString(),
                                            style: text.titleSmall?.copyWith(
                                                color: _quality == i
                                                    ? cs.onPrimaryContainer
                                                    : cs.onSurface))),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      if (_saving)
                        const Center(
                            child: Padding(
                                padding: EdgeInsets.all(8), child: CircularProgressIndicator())),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => Navigator.of(context).pop(),
                      child: Text('Cancelar', style: TextStyle(color: cs.onSurface)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _saving
                          ? null
                          : () async {
                              final userId = SupabaseConfig.auth.currentSession?.user.id;
                              if (userId == null) return;

                              setState(() => _saving = true);
                              try {
                                await ref.read(sleepRepositoryProvider).addSleepLog(
                                    userId: userId,
                                    sleepTime: _sleepTime,
                                    wakeTime: _wakeTime,
                                    quality: _quality);
                                ref.invalidate(recentSleepLogsProvider);
                                if (!mounted) return;
                                Navigator.of(context).pop();
                              } catch (e) {
                                debugPrint('SleepLogSheet save failed: $e');
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                    content: Text('Não foi possível salvar agora.')));
                              } finally {
                                if (mounted) setState(() => _saving = false);
                              }
                            },
                      icon: Icon(Icons.check_rounded, color: cs.onPrimary),
                      label: Text('Confirmar', style: TextStyle(color: cs.onPrimary)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(
      {required this.icon, required this.label, required this.value, required this.onTap});

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return InkWell(
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: cs.primaryContainer, borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: cs.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 2),
                  Text(value, style: text.titleSmall?.copyWith(color: cs.onSurface)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
