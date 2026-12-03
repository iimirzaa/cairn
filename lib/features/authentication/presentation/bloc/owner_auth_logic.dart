import 'package:cairn/core/storage/auth_session_manager.dart';
import 'package:cairn/core/storage/auth_token_storage.dart';
import 'package:cairn/features/authentication/domain/repositories/auth_repository.dart';

class OwnerAuthLogic {
  OwnerAuthLogic(this._repository, this._tokenStorage, this._session);
  final AuthRepository _repository;
  final AuthTokenStorage _tokenStorage;
  final AuthSessionManager _session;

  Future<void> login(String email, String password) =>
      _repository.loginOwner(email: email, password: password);

  Future<Map<String, dynamic>> verifyLoginOtp(String email, String otp) async {
    final payload = _unwrap(await _repository.verifyLoginOtp(email: email, otp: otp));
    final accessToken = payload['accessToken']?.toString();
    final refreshToken = payload['refreshToken']?.toString();
    if (accessToken == null || accessToken.isEmpty || refreshToken == null || refreshToken.isEmpty) {
      throw Exception('The login response did not contain both authentication tokens.');
    }
    final user = payload['user'] is Map ? Map<String, dynamic>.from(payload['user'] as Map) : <String, dynamic>{};
    await _tokenStorage.saveSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      companyName: user['companyName']?.toString() ?? payload['companyName']?.toString(),
    );
    await _session.markAuthenticated();
    return payload;
  }

  Future<void> forgotPassword(String email) => _repository.forgotPassword(email: email);
  Future<String> verifyPasswordResetOtp(String email, String otp) =>
      _repository.verifyPasswordResetOtp(email: email, otp: otp);
  Future<void> resetPassword(String token, String password) =>
      _repository.resetPassword(passwordResetToken: token, newPassword: password);

  Map<String, dynamic> _unwrap(Map<String, dynamic> response) {
    var current = response;
    while (current['accessToken'] == null && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }
}
