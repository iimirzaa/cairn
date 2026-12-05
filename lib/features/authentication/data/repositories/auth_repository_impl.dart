import 'package:cairn/core/error/exceptions.dart';
import 'package:cairn/core/error/failures.dart';
import 'package:cairn/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:cairn/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);
  final AuthRemoteDataSource _remote;

  @override
  Future<void> signUpOwner({
    required String fullName,
    required String companyName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      await _remote.signUpOwner(
        fullName: fullName,
        companyName: companyName,
        email: email,
        phone: phone,
        password: password,
      );
    } catch (error) {
      _throwFailure(error);
    }
  }

  @override
  Future<Map<String, dynamic>> verifyOtp({required String email, required String otp}) async {
    try {
      return await _remote.verifyOtp(email: email, otp: otp);
    } catch (error) {
      _throwFailure(error);
    }
  }

  @override
  Future<void> resendOtp({required String email}) async {
    try {
      await _remote.resendOtp(email: email);
    } catch (error) {
      _throwFailure(error);
    }
  }

  @override
  Future<void> loginOwner({required String email, required String password}) async {
    try { await _remote.loginOwner(email: email, password: password); } catch (error) { _throwFailure(error); }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try { await _remote.forgotPassword(email: email); } catch (error) { _throwFailure(error); }
  }

  @override
  Future<String> verifyPasswordResetOtp({required String email, required String otp}) async {
    try { return await _remote.verifyPasswordResetOtp(email: email, otp: otp); } catch (error) { _throwFailure(error); }
  }

  @override
  Future<void> resetPassword({required String passwordResetToken, required String newPassword}) async {
    try { await _remote.resetPassword(passwordResetToken: passwordResetToken, newPassword: newPassword); } catch (error) { _throwFailure(error); }
  }

  @override
  Future<Map<String, dynamic>> verifyLoginOtp({required String email, required String otp}) async {
    try { return await _remote.verifyLoginOtp(email: email, otp: otp); } catch (error) { _throwFailure(error); }
  }

  Never _throwFailure(Object error) {
    if (error is FieldValidationException) throw ValidationFailure(error.fieldErrors);
    if (error is NetworkException) throw const NetworkFailure();
    if (error is ServerException) throw ServerFailure(error.message);
    throw const ServerFailure();
  }
}
