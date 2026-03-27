import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:upflow_1/core/analytics/analytics_events.dart';
import 'package:upflow_1/core/analytics/analytics_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

class AudioSessionMeta {
  const AudioSessionMeta({
    required this.sessionId,
    required this.title,
    required this.audioUrl,
    this.thumbnailUrl,
    this.narrator,
    this.type,
    this.category,
    this.programId,
    this.source,
  });

  final String sessionId;
  final String title;
  final String audioUrl;
  final String? thumbnailUrl;
  final String? narrator;
  final String? type;
  final String? category;
  final String? programId;
  final String? source;
}

class AudioPlayerUiState {
  const AudioPlayerUiState({
    this.current,
    this.isBuffering = false,
    this.isPlaying = false,
    this.duration = Duration.zero,
    this.position = Duration.zero,
    this.bufferedPosition = Duration.zero,
    this.errorMessage,
    this.startedAt,
    this.lastCompletedSessionId,
    this.lastCompletionAt,
    this.sleepTimerEndsAt,
    this.sleepTimerRemaining = Duration.zero,
  });

  final AudioSessionMeta? current;
  final bool isBuffering;
  final bool isPlaying;
  final Duration duration;
  final Duration position;
  final Duration bufferedPosition;
  final String? errorMessage;
  final DateTime? startedAt;

  /// Used to trigger UI flows like the mood check-in.
  final String? lastCompletedSessionId;
  final DateTime? lastCompletionAt;

  /// Sleep timer
  final DateTime? sleepTimerEndsAt;
  final Duration sleepTimerRemaining;

  AudioPlayerUiState copyWith({
    AudioSessionMeta? current,
    bool? isBuffering,
    bool? isPlaying,
    Duration? duration,
    Duration? position,
    Duration? bufferedPosition,
    String? errorMessage,
    DateTime? startedAt,
    String? lastCompletedSessionId,
    DateTime? lastCompletionAt,
    DateTime? sleepTimerEndsAt,
    Duration? sleepTimerRemaining,
    bool clearError = false,
    bool clearCompletion = false,
    bool clearSleepTimer = false,
  }) {
    return AudioPlayerUiState(
      current: current ?? this.current,
      isBuffering: isBuffering ?? this.isBuffering,
      isPlaying: isPlaying ?? this.isPlaying,
      duration: duration ?? this.duration,
      position: position ?? this.position,
      bufferedPosition: bufferedPosition ?? this.bufferedPosition,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      startedAt: startedAt ?? this.startedAt,
      lastCompletedSessionId:
          clearCompletion ? null : (lastCompletedSessionId ?? this.lastCompletedSessionId),
      lastCompletionAt: clearCompletion ? null : (lastCompletionAt ?? this.lastCompletionAt),
      sleepTimerEndsAt: clearSleepTimer ? null : (sleepTimerEndsAt ?? this.sleepTimerEndsAt),
      sleepTimerRemaining:
          clearSleepTimer ? Duration.zero : (sleepTimerRemaining ?? this.sleepTimerRemaining),
    );
  }
}

final audioPlayerControllerProvider =
    NotifierProvider<AudioPlayerController, AudioPlayerUiState>(AudioPlayerController.new);

class AudioPlayerController extends Notifier<AudioPlayerUiState> {
  final _player = AudioPlayer();
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _bufferSub;

  Timer? _sleepTimer;
  Timer? _sleepTick;

  @override
  AudioPlayerUiState build() {
    ref.onDispose(() async {
      _sleepTimer?.cancel();
      _sleepTick?.cancel();
      await _posSub?.cancel();
      await _durSub?.cancel();
      await _stateSub?.cancel();
      await _bufferSub?.cancel();
      await _player.dispose();
    });

    _posSub = _player.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _durSub = _player.durationStream.listen((dur) {
      state = state.copyWith(duration: dur ?? Duration.zero);
    });

    _bufferSub = _player.bufferedPositionStream.listen((pos) {
      state = state.copyWith(bufferedPosition: pos);
    });

    _stateSub = _player.playerStateStream.listen((ps) {
      final buffering = ps.processingState == ProcessingState.loading ||
          ps.processingState == ProcessingState.buffering;
      final playing = ps.playing;
      state = state.copyWith(isBuffering: buffering, isPlaying: playing);

      if (ps.processingState == ProcessingState.completed) {
        _handleCompleted();
      }
    });

    return const AudioPlayerUiState();
  }

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    _sleepTick?.cancel();

    if (duration == null || duration <= Duration.zero) {
      state = state.copyWith(clearSleepTimer: true);
      return;
    }

    final endsAt = DateTime.now().add(duration);
    state = state.copyWith(sleepTimerEndsAt: endsAt, sleepTimerRemaining: duration);

    _sleepTick = Timer.periodic(const Duration(seconds: 1), (_) {
      final remaining = endsAt.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        state = state.copyWith(clearSleepTimer: true);
        return;
      }
      state = state.copyWith(sleepTimerRemaining: remaining);
    });

    _sleepTimer = Timer(duration, () async {
      try {
        await _player.pause();
      } catch (e) {
        debugPrint('Sleep timer pause failed: $e');
      } finally {
        state = state.copyWith(clearSleepTimer: true);
        _sleepTick?.cancel();
      }
    });
  }

  AudioPlayer get player => _player;

  Future<void> load(AudioSessionMeta meta) async {
    if (state.current?.sessionId == meta.sessionId && _player.audioSource != null) return;

    try {
      // Stop and reset the player before loading a new source.
      // Without this, the web (HTML5) audio element may serve the
      // previously-cached audio instead of the new URL.
      await _player.stop();
      await _player.seek(Duration.zero);

      state = state.copyWith(
          current: meta,
          isBuffering: true,
          clearError: true,
          startedAt: DateTime.now(),
          clearCompletion: true);
      await _player.setUrl(meta.audioUrl);
      state = state.copyWith(isBuffering: false, position: Duration.zero);
    } catch (e) {
      debugPrint('AudioPlayerController.load failed: $e');
      state =
          state.copyWith(isBuffering: false, errorMessage: 'Não foi possível carregar o áudio.');
      rethrow;
    }
  }

  Future<void> play() async {
    try {
      await _player.play();
    } catch (e) {
      debugPrint('AudioPlayerController.play failed: $e');
      state = state.copyWith(errorMessage: 'Não foi possível reproduzir.');
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (e) {
      debugPrint('AudioPlayerController.pause failed: $e');
    }
  }

  Future<void> toggle() async => state.isPlaying ? pause() : play();

  Future<void> seek(Duration position) async {
    try {
      await _player.seek(position);
    } catch (e) {
      debugPrint('AudioPlayerController.seek failed: $e');
    }
  }

  Future<void> rewind15() async {
    final target = state.position - const Duration(seconds: 15);
    await seek(target < Duration.zero ? Duration.zero : target);
  }

  Future<void> forward15() async {
    final max = state.duration;
    final target = state.position + const Duration(seconds: 15);
    await seek(target > max ? max : target);
  }

  void clearCompletionTrigger() => state = state.copyWith(clearCompletion: true);

  Future<void> completeSession({int? moodAfter, bool completed = true}) async {
    final current = state.current;
    final startedAt = state.startedAt;
    if (current == null) return;

    final session = SupabaseConfig.auth.currentSession;
    final isAuthed = session?.user.id != null;
    if (!isAuthed) {
      state = state.copyWith(errorMessage: 'Você precisa estar logado para salvar seu progresso.');
      return;
    }

    final completedAt = DateTime.now();
    final durationPlayedSeconds = state.position.inSeconds;
    final progressSeconds = state.position.inSeconds;

    try {
      debugPrint('[SessionComplete] Starting RPC call for session: ${current.sessionId}');
      await _callCompleteSessionRpc(
        client: SupabaseConfig.client,
        sessionId: current.sessionId,
        programId: current.programId,
        startedAt: startedAt,
        completedAt: completedAt,
        durationPlayedSeconds: durationPlayedSeconds,
        progressSeconds: progressSeconds,
        moodAfter: moodAfter,
        completed: completed,
        source: current.source,
      );
      debugPrint('[SessionComplete] RPC call succeeded');

      await ref.read(analyticsServiceProvider).capture(
        AnalyticsEvents.sessionCompleted,
        properties: {
          'session_id': current.sessionId,
          'program_id': current.programId,
          'source': current.source,
          'type': current.type,
          'category': current.category,
          'completed': completed,
          'mood_after': moodAfter,
          'duration_played_s': durationPlayedSeconds,
          'progress_s': progressSeconds,
        },
      );

      state =
          state.copyWith(lastCompletedSessionId: current.sessionId, lastCompletionAt: completedAt);
    } catch (e) {
      debugPrint('[SessionComplete] ❌ RPC FAILED: $e');
      state = state.copyWith(errorMessage: 'Não foi possível salvar sua sessão agora.');
      rethrow;
    }
  }

  Future<void> _handleCompleted() async {
    final current = state.current;
    if (current == null) return;

    // Dispara o gatilho: a UI decide quando abrir o mood check-in.
    state =
        state.copyWith(lastCompletedSessionId: current.sessionId, lastCompletionAt: DateTime.now());
  }
}

Future<void> _callCompleteSessionRpc({
  required SupabaseClient client,
  required String sessionId,
  required DateTime? startedAt,
  required DateTime completedAt,
  required int durationPlayedSeconds,
  required int progressSeconds,
  required bool completed,
  int? moodAfter,
  String? programId,
  String? source,
}) async {
  final startedAtIso = (startedAt ?? DateTime.now()).toUtc().toIso8601String();
  final completedAtIso = completedAt.toUtc().toIso8601String();

  // A RPC no banco (migrations/20260314000200_rpcs.sql) usa `auth.uid()` internamente,
  // então NÃO recebe `user_id` como parâmetro. Ela espera os parâmetros prefixados com `p_`.
  final params = {
    'p_session_id': sessionId,
    'p_program_id': programId,
    'p_started_at': startedAtIso,
    'p_completed_at': completedAtIso,
    'p_duration_played': durationPlayedSeconds,
    'p_progress_seconds': progressSeconds,
    'p_mood_after': moodAfter,
    'p_completed': completed,
    'p_source': source ?? 'catalog',
  };

  debugPrint('[RPC] complete_session params: $params');
  try {
    final result = await client.rpc('complete_session', params: params);
    debugPrint('[RPC] ✅ Success: $result');
  } catch (e) {
    debugPrint('[RPC] ❌ Error calling complete_session: $e');
    rethrow;
  }
}
