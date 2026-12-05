import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthTokenStorage {
  AuthTokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _accessKey = 'owner_access_token';
  static const _refreshKey = 'owner_refresh_token';
  static const _companyKey = 'owner_company_name';

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    String? companyName,
  }) async {
    try {
      await _storage.write(key: _accessKey, value: accessToken);
      await _storage.write(key: _refreshKey, value: refreshToken);
      if (companyName != null && companyName.isNotEmpty) {
        await _storage.write(key: _companyKey, value: companyName);
      }
    } catch (_) {
      // A partially persisted token pair must never be treated as a session.
      await clear();
      rethrow;
    }
  }

  Future<String?> get accessToken => _storage.read(key: _accessKey);
  Future<String?> get refreshToken => _storage.read(key: _refreshKey);
  Future<String?> get companyName => _storage.read(key: _companyKey);

  Future<bool> hasSession() async =>
      (await accessToken)?.isNotEmpty == true &&
      (await refreshToken)?.isNotEmpty == true;

  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _companyKey);
  }
}
