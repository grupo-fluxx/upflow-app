import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure storage for refresh tokens using platform-native encryption.
class SecureTokenStorage {
  static const _refreshTokenKey = 'supabase_refresh_token';
  static const _tokenExpiryKey = 'supabase_token_expiry';

  final _storage = const FlutterSecureStorage();

  /// Stores refresh token securely with expiry timestamp.
  Future<void> saveRefreshToken(String token, {DateTime? expiresAt}) async {
    await _storage.write(key: _refreshTokenKey, value: token);
    if (expiresAt != null) {
      await _storage.write(
        key: _tokenExpiryKey,
        value: expiresAt.toIso8601String(),
      );
    }
  }

  /// Retrieves stored refresh token.
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  /// Retrieves token expiry timestamp.
  Future<DateTime?> getTokenExpiry() async {
    final expiryStr = await _storage.read(key: _tokenExpiryKey);
    if (expiryStr == null) return null;
    return DateTime.tryParse(expiryStr);
  }

  /// Invalidates stored tokens.
  Future<void> invalidateTokens() async {
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _tokenExpiryKey);
  }

  /// Checks if token exists and is still valid.
  Future<bool> hasValidToken() async {
    final token = await getRefreshToken();
    if (token == null) return false;

    final expiry = await getTokenExpiry();
    if (expiry == null) return true; // No expiry = assume valid

    return DateTime.now().isBefore(expiry);
  }
}
