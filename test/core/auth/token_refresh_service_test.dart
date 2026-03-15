import 'package:flutter_test/flutter_test.dart';
import 'package:upflow_1/core/auth/secure_token_storage.dart';
import 'package:upflow_1/core/auth/token_refresh_service.dart';

void main() {
  group('SecureTokenStorage', () {
    late SecureTokenStorage storage;

    setUp(() {
      // Use fake storage instead of real plugin
      storage = SecureTokenStorage(storage: _FakeTokenStorage());
    });

    test('saves and retrieves refresh token', () async {
      const token = 'test_refresh_token_123';
      await storage.saveRefreshToken(token);

      final retrieved = await storage.getRefreshToken();
      expect(retrieved, equals(token));
    });

    test('saves and retrieves token expiry', () async {
      const token = 'test_token';
      final expiry = DateTime.now().add(const Duration(hours: 1));
      await storage.saveRefreshToken(token, expiresAt: expiry);

      final retrievedExpiry = await storage.getTokenExpiry();
      expect(retrievedExpiry, isNotNull);
      expect(retrievedExpiry?.year, equals(expiry.year));
      expect(retrievedExpiry?.month, equals(expiry.month));
      expect(retrievedExpiry?.day, equals(expiry.day));
    });

    test('invalidates tokens', () async {
      const token = 'test_token';
      await storage.saveRefreshToken(token);

      await storage.invalidateTokens();

      final retrieved = await storage.getRefreshToken();
      expect(retrieved, isNull);
    });

    test('hasValidToken returns true for unexpired token', () async {
      const token = 'test_token';
      final futureExpiry = DateTime.now().add(const Duration(hours: 1));
      await storage.saveRefreshToken(token, expiresAt: futureExpiry);

      final isValid = await storage.hasValidToken();
      expect(isValid, isTrue);
    });

    test('hasValidToken returns false for missing token', () async {
      final isValid = await storage.hasValidToken();
      expect(isValid, isFalse);
    });

    test('hasValidToken returns false for expired token', () async {
      const token = 'test_token';
      final pastExpiry = DateTime.now().subtract(const Duration(hours: 1));
      await storage.saveRefreshToken(token, expiresAt: pastExpiry);

      final isValid = await storage.hasValidToken();
      expect(isValid, isFalse);
    });

    test('hasValidToken returns true when no expiry is set', () async {
      const token = 'test_token';
      await storage.saveRefreshToken(token);

      final isValid = await storage.hasValidToken();
      expect(isValid, isTrue);
    });
  });

  group('TokenRefreshService', () {
    late TokenRefreshService service;
    late FakeSecureTokenStorage fakeStorage;

    setUp(() {
      fakeStorage = FakeSecureTokenStorage();
      service = TokenRefreshService(storage: fakeStorage);
    });

    tearDown(() {
      service.stop();
    });

    test('starts without errors', () {
      service.start();
      expect(() => service.start(), returnsNormally);
    });

    test('stops without errors', () {
      service.start();
      expect(() => service.stop(), returnsNormally);
    });

    test('clearTokens delegates to storage', () async {
      await fakeStorage.saveRefreshToken('test_token');
      await service.clearTokens();

      final token = await fakeStorage.getRefreshToken();
      expect(token, isNull);
    });

    test('hasValidToken delegates to storage', () async {
      final beforeSave = await service.hasValidToken();
      expect(beforeSave, isFalse);

      await fakeStorage.saveRefreshToken('test_token');
      final afterSave = await service.hasValidToken();
      expect(afterSave, isTrue);
    });
  });
}

/// Fake implementation of token storage for testing (in-memory).
class _FakeTokenStorage implements ITokenStorage {
  final _store = <String, String>{};

  @override
  Future<void> write({required String key, required String value}) async {
    _store[key] = value;
  }

  @override
  Future<String?> read({required String key}) async {
    return _store[key];
  }

  @override
  Future<void> delete({required String key}) async {
    _store.remove(key);
  }
}

/// Fake implementation for testing (doesn't require FlutterSecureStorage platform channels).
class FakeSecureTokenStorage extends SecureTokenStorage {
  final _tokenStore = <String, String>{};

  FakeSecureTokenStorage() : super(storage: _FakeTokenStorage());

  @override
  Future<void> saveRefreshToken(String token, {DateTime? expiresAt}) async {
    _tokenStore['refresh_token'] = token;
    if (expiresAt != null) {
      _tokenStore['token_expiry'] = expiresAt.toIso8601String();
    }
  }

  @override
  Future<String?> getRefreshToken() async {
    return _tokenStore['refresh_token'];
  }

  @override
  Future<DateTime?> getTokenExpiry() async {
    final expiryStr = _tokenStore['token_expiry'];
    if (expiryStr == null) return null;
    return DateTime.tryParse(expiryStr);
  }

  @override
  Future<void> invalidateTokens() async {
    _tokenStore.clear();
  }

  @override
  Future<bool> hasValidToken() async {
    final token = await getRefreshToken();
    if (token == null) return false;

    final expiry = await getTokenExpiry();
    if (expiry == null) return true;

    return DateTime.now().isBefore(expiry);
  }
}
