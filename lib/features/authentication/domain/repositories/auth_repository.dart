
abstract class AuthRepository {
  Future<void> signUpOwner({required String fullName, required String companyName, required String email, required String phone, required String password});
  Future<Map<String, dynamic>> verifyOtp({required String email, required String otp});
  Future<void> resendOtp({required String email});
  Future<void> loginOwner({required String email, required String password});
  Future<Map<String, dynamic>> verifyLoginOtp({required String email, required String otp});
  Future<void> forgotPassword({required String email});
  Future<String> verifyPasswordResetOtp({required String email, required String otp});
  Future<void> resetPassword({required String passwordResetToken, required String newPassword});
}
