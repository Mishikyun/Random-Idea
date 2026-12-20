import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

/// Testable key-value secure storage abstraction.
abstract interface class SecureKeyValueStore {
  Future<String?> read({required String key});
  Future<void> write({required String key, required String value});
  Future<void> delete({required String key});
  Future<void> deleteAll();
}

/// Platform-backed implementation (iOS Keychain / Android EncryptedSharedPreferences).
class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  FlutterSecureKeyValueStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}

/// Manages persisted session tokens and the device's unique Active Alarm Device ID.
class SecureTokenStorage {
  SecureTokenStorage({
    required SecureKeyValueStore store,
    Uuid? uuid,
  })  : _store = store,
        _uuid = uuid ?? const Uuid();

  static const String _accessTokenKey = 'sd_access_token';
  static const String _refreshTokenKey = 'sd_refresh_token';
  static const String _deviceIdKey = 'sd_active_device_id';

  final SecureKeyValueStore _store;
  final Uuid _uuid;

  Future<String?> readAccessToken() => _store.read(key: _accessTokenKey);

  Future<String?> readRefreshToken() => _store.read(key: _refreshTokenKey);

  Future<void> saveSessionTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _store.write(key: _accessTokenKey, value: accessToken);
    await _store.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<void> clearSessionTokens() async {
    await _store.delete(key: _accessTokenKey);
    await _store.delete(key: _refreshTokenKey);
  }

  /// Returns a persistent UUIDv4 identifying this physical phone as an Active Alarm Device.
  Future<String> getOrCreateDeviceId() async {
    final existing = await _store.read(key: _deviceIdKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final generated = _uuid.v4();
    await _store.write(key: _deviceIdKey, value: generated);
    return generated;
  }

  Future<void> clearAllOnAccountDeletion() => _store.deleteAll();
}
