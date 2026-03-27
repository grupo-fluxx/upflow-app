import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.title,
    required this.description,
    required this.narrator,
    required this.audioUrl,
    required this.thumbnailUrl,
    required this.durationSeconds,
    required this.type,
    required this.category,
  });

  final String id;
  final String title;
  final String? description;
  final String? narrator;
  final String audioUrl;
  final String? thumbnailUrl;
  final int durationSeconds;
  final String type;
  final String? category;

  static SessionRecord fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final title = (json['title'] ?? '').toString();
    final audioUrl = (json['audio_url'] ?? '').toString();

    if (id.isEmpty || title.isEmpty || audioUrl.isEmpty) {
      throw StateError('Invalid session row: id/title/audio_url are required.');
    }

    return SessionRecord(
      id: id,
      title: title,
      description: (json['description'] as String?),
      narrator: (json['narrator'] as String?),
      audioUrl: audioUrl,
      thumbnailUrl: (json['thumbnail_url'] as String?),
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      type: (json['type'] ?? '').toString(),
      category: (json['category'] as String?),
    );
  }
}

class SessionRepository {
  SessionRepository({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  Future<SessionRecord> fetchById(String id) async {
    try {
      final row = await _client
          .from('sessions')
          .select(
              'id,title,description,narrator,audio_url,thumbnail_url,duration_seconds,type,category')
          .eq('id', id)
          .maybeSingle();

      if (row == null) throw StateError('Session not found: $id');
      return SessionRecord.fromJson((row as Map).cast<String, dynamic>());
    } catch (e) {
      debugPrint('SessionRepository.fetchById failed: $e');
      rethrow;
    }
  }

  Future<List<SessionRecord>> fetchList(
      {String? type,
      String? category,
      String? tag,
      int offset = 0,
      int limit = 20,
      String orderBy = 'created_at',
      bool descending = true}) async {
    try {
      dynamic query = _client.from('sessions').select(
          'id,title,description,narrator,audio_url,thumbnail_url,duration_seconds,type,category');
      if (type != null) query = query.eq('type', type);
      if (category != null) query = query.eq('category', category);
      if (tag != null) query = query.contains('tags', [tag]);
      query = query.order(orderBy, ascending: !descending).range(offset, offset + limit - 1);

      final rows = await query;
      final list = (rows as List).cast<Map<String, dynamic>>();
      return list.map(SessionRecord.fromJson).toList(growable: false);
    } catch (e) {
      debugPrint('SessionRepository.fetchList failed: $e');
      rethrow;
    }
  }
}
