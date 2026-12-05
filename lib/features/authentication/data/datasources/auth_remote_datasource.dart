import 'package:cairn/core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class AuthRemoteDataSource {
  Future<void> signUpOwner({required String fullName, required String companyName, required String email, required String phone, required String password});
  Future<Map<String, dynamic>> verifyOtp({required String email, required String otp});
  Future<void> resendOtp({required String email});
  Future<void> loginOwner({required String email, required String password});
  Future<Map<String, dynamic>> verifyLoginOtp({required String email, required String otp});
  Future<void> forgotPassword({required String email});
  Future<String> verifyPasswordResetOtp({required String email, required String otp});
  Future<void> resetPassword({required String passwordResetToken, required String newPassword});
}

class ApiAuthRemoteDataSource implements AuthRemoteDataSource {
  const ApiAuthRemoteDataSource(this._dio);
  final Dio _dio;

  @override
  Future<void> signUpOwner({required String fullName, required String companyName, required String email, required String phone, required String password}) async {
    try {
      await _dio.post('/auth/owner/signup', data: {'fullName': fullName, 'companyName': companyName, 'email': email, 'phone': phone, 'password': password});
    } on DioException catch (e) { throw _mapError(e); }
  }

  @override
  Future<Map<String, dynamic>> verifyOtp({required String email, required String otp}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>('/auth/owner/verify-otp', data: {'email': email, 'otp': otp, 'purpose': 'signup'});
      return response.data ?? <String, dynamic>{};
    } on DioException catch (e) { throw _mapError(e); }
  }

  @override
  Future<void> resendOtp({required String email}) async {
    try {
      await _dio.post('/auth/owner/resend-otp', data: {'email': email});
    } on DioException catch (e) { throw _mapError(e); }
  }

  @override
  Future<void> loginOwner({required String email, required String password}) async {
    try {
      await _dio.post('/auth/owner/login', data: {'email': email, 'password': password});
    } on DioException catch (e) { throw _mapError(e); }
  }

  @override
  Future<Map<String, dynamic>> verifyLoginOtp({required String email, required String otp}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>('/auth/owner/verify-otp', data: {'email': email, 'otp': otp, 'purpose': 'login'});
      return response.data ?? <String, dynamic>{};
    } on DioException catch (e) { throw _mapError(e); }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      await _dio.post('/auth/owner/forgot-password', data: {'email': email});
    } on DioException catch (e) { throw _mapError(e); }
  }

  @override
  Future<String> verifyPasswordResetOtp({required String email, required String otp}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>('/auth/owner/verify-otp', data: {'email': email, 'otp': otp, 'purpose': 'password_reset'});
      final body = response.data ?? {};
      final token = body['passwordResetToken']?.toString();
      if (token == null || token.isEmpty) throw const ServerException('The reset token was missing from the response.');
      return token;
    } on DioException catch (e) { throw _mapError(e); }
  }

  @override
  Future<void> resetPassword({required String passwordResetToken, required String newPassword}) async {
    try {
      await _dio.post('/auth/owner/reset-password', data: {'passwordResetToken': passwordResetToken, 'newPassword': newPassword});
    } on DioException catch (e) { throw _mapError(e); }
  }

  Exception _mapError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.sendTimeout || e.type == DioExceptionType.receiveTimeout || e.type == DioExceptionType.connectionError) return const NetworkException();
    final data = e.response?.data;
    final body = data is Map ? data : <String, dynamic>{};
    final status = e.response?.statusCode;
    if (status == 409 || status == 422) {
      final raw = body['errors'];
      final errors = raw is Map ? raw.map((key, value) => MapEntry(key.toString(), value.toString())) : <String, String>{};
      if (errors.isNotEmpty) return FieldValidationException(errors);
    }
    return ServerException(body['message']?.toString() ?? 'Something went wrong. Please try again.');
  }
}
