import 'package:cairn/core/storage/auth_session_manager.dart';
import 'package:cairn/core/storage/auth_token_storage.dart';
import 'package:cairn/features/authentication/domain/repositories/auth_repository.dart';
import 'package:cairn/features/authentication/domain/usecase/sign_up_owner.dart';

class OwnerSignupLogic {
  OwnerSignupLogic({required SignUpOwner signUpOwner, required AuthRepository repository,
    required AuthTokenStorage tokenStorage, required AuthSessionManager session})
      : _signUpOwner = signUpOwner, _repository = repository,
        _tokenStorage = tokenStorage, _session = session;

  final SignUpOwner _signUpOwner;
  final AuthRepository _repository;
  final AuthTokenStorage _tokenStorage;
  final AuthSessionManager _session;

  Future<void> signUp({required String fullName, required String companyName,
    required String email, required String phone, required String password}) =>
      _signUpOwner(SignUpParams(fullName: fullName, companyName: companyName,
        email: email, phone: phone, password: password));

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    final payload = _unwrap(await _repository.verifyOtp(email: email, otp: otp));
    final accessToken = payload['accessToken']?.toString();
    final refreshToken = payload['refreshToken']?.toString();
    if (accessToken == null || accessToken.isEmpty || refreshToken == null || refreshToken.isEmpty) {
      throw Exception('The verification response did not contain both authentication tokens.');
    }
    final user = payload['user'] is Map ? Map<String, dynamic>.from(payload['user'] as Map) : <String, dynamic>{};
    await _tokenStorage.saveSession(accessToken: accessToken, refreshToken: refreshToken,
      companyName: user['companyName']?.toString());
    await _session.markAuthenticated();
    return user;
  }

  Future<void> resendOtp(String email) => _repository.resendOtp(email: email);

  Map<String, dynamic> _unwrap(Map<String, dynamic> response) {
    var current = response;
    while (current['accessToken'] == null && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }
}
