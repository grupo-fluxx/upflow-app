import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

@immutable
class AuthUiState {
  const AuthUiState({this.isLoading = false, this.error});

  final bool isLoading;
  final String? error;

  AuthUiState copyWith({bool? isLoading, String? error}) =>
      AuthUiState(isLoading: isLoading ?? this.isLoading, error: error);
}

class AuthController extends Notifier<AuthUiState> {
  @override
  AuthUiState build() => const AuthUiState();

  GoTrueClient get _auth => SupabaseConfig.auth;

  Future<User> signUpWithEmail({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _auth.signUp(email: email, password: password);
      final user = res.user;
      if (user == null) throw StateError('Supabase signUp returned null user');
      return user;
    } on AuthException catch (e) {
      debugPrint('signUpWithEmail AuthException: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('signUpWithEmail failed: $e');
      rethrow;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<User> signInWithEmail({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _auth.signInWithPassword(email: email, password: password);
      final user = res.user;
      if (user == null) throw StateError('Supabase signIn returned null user');
      return user;
    } on AuthException catch (e) {
      debugPrint('signInWithEmail AuthException: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('signInWithEmail failed: $e');
      rethrow;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : null,
      );
    } on AuthException catch (e) {
      debugPrint('signInWithGoogle AuthException: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('signInWithGoogle failed: $e');
      rethrow;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthUiState>(AuthController.new);
