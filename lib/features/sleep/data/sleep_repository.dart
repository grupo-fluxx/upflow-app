import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SleepLogRecord {
  const SleepLogRecord(
      {required this.id,
      required this.userId,
      required this.sleepTime,
      required this.wakeTime,
      required this.quality,
      required this.date,
      required this.createdAt});

  final String id;
  final String userId;
  final DateTime sleepTime;
  final DateTime wakeTime;
  final int quality;
  final DateTime date;
  final DateTime createdAt;

  static SleepLogRecord fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final userId = (json['user_id'] ?? '').toString();
    if (id.isEmpty || userId.isEmpty)
      throw StateError('Invalid sleep_logs row: id/user_id are required.');

    DateTime parseDt(dynamic v) {
      if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
      if (v is DateTime) return v;
      return DateTime.tryParse(v.toString()) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }

    return SleepLogRecord(
      id: id,
      userId: userId,
      sleepTime: parseDt(json['sleep_time']),
      wakeTime: parseDt(json['wake_time']),
      quality: (json['quality'] as num?)?.toInt() ?? 0,
      date: parseDt(json['date']).toLocal(),
      createdAt: parseDt(json['created_at']),
    );
  }
}

class SleepRepository {
  SleepRepository({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  Future<List<SleepLogRecord>> fetchRecentLogs(
      {required String userId, int limit = 14, int offset = 0}) async {
    try {
      final rows = await _client
          .from('sleep_logs')
          .select('id,user_id,sleep_time,wake_time,quality,date,created_at')
          .eq('user_id', userId)
          .order('date', ascending: false)
          .range(offset, offset + limit - 1);

      final list = (rows as List).cast<Map<String, dynamic>>();
      return list.map(SleepLogRecord.fromJson).toList(growable: false);
    } catch (e) {
      debugPrint('SleepRepository.fetchRecentLogs failed: $e');
      rethrow;
    }
  }

  Future<void> addSleepLog(
      {required String userId,
      required DateTime sleepTime,
      required DateTime wakeTime,
      required int quality}) async {
    try {
      final date = DateTime(wakeTime.year, wakeTime.month, wakeTime.day).toUtc();
      await _client.from('sleep_logs').insert({
        'user_id': userId,
        'sleep_time': sleepTime.toUtc().toIso8601String(),
        'wake_time': wakeTime.toUtc().toIso8601String(),
        'quality': quality,
        'date': date.toIso8601String(),
      });
    } catch (e) {
      debugPrint('SleepRepository.addSleepLog failed: $e');
      rethrow;
    }
  }
}
