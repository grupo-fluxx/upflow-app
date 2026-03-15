import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:upflow_1/core/auth/secure_token_storage.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

/// Service that manages automatic token refresh with 5-minute warning buffer.
///
/// Tokens are refreshed proactively when they have 5 minutes or less until expiry,
/// preventing mid-session logouts. Refresh tokens are stored securely and invalidated
/// after use.
class TokenRefreshService {
  TokenRefreshService({SecureTokenStorage? storage}) : _storage = storage ?? SecureTokenStorage();

  final SecureTokenStorage _storage;
  Timer? _refreshTimer;

  static const _refreshBufferMinutes = 5;
  static const _checkIntervalSeconds = 60;

  /// Starts the token refresh monitoring loop.
  ///
  /// Should be called once during app initialization.
  /// Checks token expiry every 60 seconds and refreshes if needed.
  void start() {
    debugPrint('[TokenRefreshService] Starting token refresh monitor');
    _scheduleNextCheck();
  }

  /// Stops the token refresh monitor.
  void stop() {
    debugPrint('[TokenRefreshService] Stopping token refresh monitor');
    _refreshTimer?.cancel();
  }

  /// Forcefully refreshes the current session immediately.
  Future<void> refreshNow() async {
    debugPrint('[TokenRefreshService] Forcing immediate token refresh');
    await _performRefresh();
  }

  Future<void> _scheduleNextCheck() async {
    _refreshTimer = Timer.periodic(
      const Duration(seconds: _checkIntervalSeconds),
      (_) async {
        await _checkAndRefreshIfNeeded();
      },
    );
  }

  Future<void> _checkAndRefreshIfNeeded() async {
    try {
      final session = SupabaseConfig.auth.currentSession;
      if (session == null) {
        debugPrint('[TokenRefreshService] No active session');
        return;
      }

      // Calculate time until expiry using expiresIn (seconds) if available
      final expiresIn = session.expiresIn;
      if (expiresIn == null) {
        debugPrint('[TokenRefreshService] Session has no expiry info');
        return;
      }

      final expiryDuration = Duration(seconds: expiresIn);
      if (expiryDuration.inMinutes <= _refreshBufferMinutes) {
        debugPrint(
          '[TokenRefreshService] Token expires in ${expiryDuration.inMinutes} min, refreshing now',
        );
        await _performRefresh();
      }
    } catch (e) {
      debugPrint('[TokenRefreshService] Error checking token expiry: $e');
    }
  }

  Future<void> _performRefresh() async {
    try {
      final auth = SupabaseConfig.auth;
      final currentSession = auth.currentSession;

      if (currentSession == null) {
        debugPrint('[TokenRefreshService] No session to refresh');
        return;
      }

      // Perform the actual refresh
      final authResponse = await auth.refreshSession();
      final newSession = authResponse.session;

      if (newSession != null) {
        // Calculate expiry time from expiresIn (seconds)
        final expiresIn = newSession.expiresIn;
        final expiresAt = expiresIn != null
            ? DateTime.now().add(Duration(seconds: expiresIn))
            : null;

        // Store the new refresh token securely
        await _storage.saveRefreshToken(
          newSession.refreshToken ?? '',
          expiresAt: expiresAt,
        );
        debugPrint('[TokenRefreshService] Token refreshed successfully');
      } else {
        debugPrint('[TokenRefreshService] Failed to refresh token - null session');
      }
    } catch (e) {
      debugPrint('[TokenRefreshService] Error refreshing token: $e');
      // Don't rethrow - let the app continue, next refresh attempt will try again
    }
  }

  /// Clears all stored tokens (logout).
  Future<void> clearTokens() async {
    debugPrint('[TokenRefreshService] Clearing stored tokens');
    await _storage.invalidateTokens();
  }

  /// Checks if a valid token is available.
  Future<bool> hasValidToken() async {
    return await _storage.hasValidToken();
  }
}
