import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:upflow_1/features/session/data/session_repository.dart';

class ProgramRecord {
  const ProgramRecord({
    required this.id,
    required this.title,
    this.subtitle,
    this.description,
    this.thumbnailUrl,
    this.coverUrl,
    this.authorName,
    this.authorBio,
    this.authorAvatarUrl,
    this.category,
    this.durationDays,
    this.totalSessions,
    this.difficulty,
    required this.accessType,
    this.priceCents,
    this.hotmartProductId,
    this.isFeatured = false,
    this.sortOrder,
    this.scienceNote,
    this.methodPillar,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String? description;
  final String? thumbnailUrl;
  final String? coverUrl;
  final String? authorName;
  final String? authorBio;
  final String? authorAvatarUrl;
  final String? category;
  final int? durationDays;
  final int? totalSessions;
  final String? difficulty;
  final String accessType; // subscription | paid
  final int? priceCents;
  final String? hotmartProductId;
  final bool isFeatured;
  final int? sortOrder;
  final String? scienceNote;
  final String? methodPillar;

  static ProgramRecord fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final title = (json['title'] ?? '').toString();
    final accessType = (json['access_type'] ?? 'subscription').toString();
    if (id.isEmpty || title.isEmpty)
      throw StateError('Invalid programs row: id/title are required.');

    return ProgramRecord(
      id: id,
      title: title,
      subtitle: (json['subtitle'] as String?),
      description: (json['description'] as String?),
      thumbnailUrl: (json['thumbnail_url'] as String?),
      coverUrl: (json['cover_url'] as String?),
      authorName: (json['author_name'] as String?),
      authorBio: (json['author_bio'] as String?),
      authorAvatarUrl: (json['author_avatar_url'] as String?),
      category: (json['category'] as String?),
      durationDays: (json['duration_days'] as num?)?.toInt(),
      totalSessions: (json['total_sessions'] as num?)?.toInt(),
      difficulty: (json['difficulty'] as String?),
      accessType: accessType,
      priceCents: (json['price'] as num?)?.toInt(),
      hotmartProductId: (json['hotmart_product_id'] as String?),
      isFeatured: (json['is_featured'] as bool?) ?? false,
      sortOrder: (json['sort_order'] as num?)?.toInt(),
      scienceNote: (json['science_note'] as String?),
      methodPillar: (json['method_pillar'] as String?),
    );
  }

  String get priceLabel {
    final cents = priceCents;
    if (accessType != 'paid' || cents == null) return '';
    final v = (cents / 100.0);
    return 'R\$${v.toStringAsFixed(2).replaceAll('.', ',')}';
  }
}

class ProgramScheduleEntry {
  const ProgramScheduleEntry(
      {required this.dayNumber,
      required this.sortOrder,
      required this.isBonus,
      required this.session});

  final int dayNumber;
  final int sortOrder;
  final bool isBonus;
  final SessionRecord session;

  static ProgramScheduleEntry fromJson(Map<String, dynamic> json) {
    final day = (json['day_number'] as num?)?.toInt() ?? 0;
    final sortOrder = (json['sort_order'] as num?)?.toInt() ?? 0;
    final isBonus = (json['is_bonus'] as bool?) ?? false;
    final sessionJson = (json['sessions'] as Map?)?.cast<String, dynamic>();
    if (day <= 0 || sessionJson == null) throw StateError('Invalid program_sessions join row.');
    return ProgramScheduleEntry(
        dayNumber: day,
        sortOrder: sortOrder,
        isBonus: isBonus,
        session: SessionRecord.fromJson(sessionJson));
  }
}

class UserProgramStatus {
  const UserProgramStatus(
      {required this.status, required this.currentDay, this.startedAt, this.completedAt});

  final String status; // active/completed/abandoned
  final int currentDay;
  final DateTime? startedAt;
  final DateTime? completedAt;

  static UserProgramStatus fromJson(Map<String, dynamic> json) {
    return UserProgramStatus(
      status: (json['status'] ?? 'active').toString(),
      currentDay: (json['current_day'] as num?)?.toInt() ?? 1,
      startedAt: DateTime.tryParse((json['started_at'] ?? '').toString()),
      completedAt: DateTime.tryParse((json['completed_at'] ?? '').toString()),
    );
  }
}

class ProgramRepository {
  ProgramRepository({required SupabaseClient client}) : _client = client;

  final SupabaseClient _client;

  static const _programSelect =
      'id,title,subtitle,description,thumbnail_url,cover_url,author_name,author_bio,author_avatar_url,category,duration_days,total_sessions,difficulty,access_type,price,hotmart_product_id,is_featured,sort_order,science_note,method_pillar';

  Future<List<ProgramRecord>> fetchFeatured({int limit = 10}) async {
    try {
      final rows = await _client
          .from('programs')
          .select(_programSelect)
          .eq('is_featured', true)
          .order('sort_order', ascending: true)
          .limit(limit);
      final list = (rows as List).cast<Map<String, dynamic>>();
      return list.map(ProgramRecord.fromJson).toList(growable: false);
    } catch (e) {
      debugPrint('ProgramRepository.fetchFeatured failed: $e');
      rethrow;
    }
  }

  Future<List<ProgramRecord>> fetchList({String? category, int offset = 0, int limit = 20}) async {
    try {
      dynamic query = _client.from('programs').select(_programSelect);
      if (category != null && category.trim().isNotEmpty) query = query.eq('category', category);
      query = query
          .order('sort_order', ascending: true)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);
      final rows = await query;
      final list = (rows as List).cast<Map<String, dynamic>>();
      return list.map(ProgramRecord.fromJson).toList(growable: false);
    } catch (e) {
      debugPrint('ProgramRepository.fetchList failed: $e');
      rethrow;
    }
  }

  Future<ProgramRecord> fetchById(String id) async {
    try {
      final row = await _client.from('programs').select(_programSelect).eq('id', id).maybeSingle();
      if (row == null) throw StateError('Program not found: $id');
      return ProgramRecord.fromJson((row as Map).cast<String, dynamic>());
    } catch (e) {
      debugPrint('ProgramRepository.fetchById failed: $e');
      rethrow;
    }
  }

  Future<List<ProgramScheduleEntry>> fetchSchedule(String programId) async {
    try {
      final rows = await _client
          .from('program_sessions')
          .select(
              'day_number,sort_order,is_bonus,sessions(id,title,description,narrator,audio_url,thumbnail_url,duration_seconds,type,category)')
          .eq('program_id', programId)
          .order('day_number', ascending: true)
          .order('sort_order', ascending: true);

      final list = (rows as List).cast<Map<String, dynamic>>();
      return list.map(ProgramScheduleEntry.fromJson).toList(growable: false);
    } catch (e) {
      debugPrint('ProgramRepository.fetchSchedule failed: $e');
      rethrow;
    }
  }

  Future<UserProgramStatus?> fetchUserProgramStatus(
      {required String userId, required String programId}) async {
    try {
      final row = await _client
          .from('user_programs')
          .select('status,current_day,started_at,completed_at')
          .eq('user_id', userId)
          .eq('program_id', programId)
          .order('started_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (row == null) return null;
      return UserProgramStatus.fromJson((row as Map).cast<String, dynamic>());
    } catch (e) {
      debugPrint('ProgramRepository.fetchUserProgramStatus failed: $e');
      rethrow;
    }
  }

  Future<UserProgramStatus> startOrResumeProgram(
      {required String userId, required String programId}) async {
    try {
      final existing = await fetchUserProgramStatus(userId: userId, programId: programId);
      if (existing != null) return existing;

      final inserted = await _client
          .from('user_programs')
          .insert(
              {'user_id': userId, 'program_id': programId, 'status': 'active', 'current_day': 1})
          .select('status,current_day,started_at,completed_at')
          .single();
      return UserProgramStatus.fromJson((inserted as Map).cast<String, dynamic>());
    } catch (e) {
      debugPrint('ProgramRepository.startOrResumeProgram failed: $e');
      rethrow;
    }
  }
}
