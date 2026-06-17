import '../utils/constants.dart';
import 'secure_storage_service.dart';

/// Manages JWT access + refresh tokens via secure storage.
class TokenService {
  final SecureStorageService _secureStorage;

  TokenService({required SecureStorageService secureStorage})
    : _secureStorage = secureStorage;

  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: StorageKeys.accessToken);
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: StorageKeys.refreshToken);
  }

  /// Persist both tokens after login or token refresh.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      await Future.wait([
        _secureStorage.write(key: StorageKeys.accessToken, value: accessToken),
        _secureStorage.write(
          key: StorageKeys.refreshToken,
          value: refreshToken,
        ),
      ]);
    } catch (e) {
      throw Exception('Failed to save tokens');
    }
  }

  /// Call on logout or refresh failure.
  Future<void> clearTokens() async {
    await Future.wait([
      _secureStorage.delete(key: StorageKeys.accessToken),
      _secureStorage.delete(key: StorageKeys.refreshToken),
    ]);
  }

  Future<bool> hasValidTokens() async {
    final access = await getAccessToken();
    return access != null && access.isNotEmpty;
  }
}
