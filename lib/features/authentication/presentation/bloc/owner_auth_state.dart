part of 'owner_auth_bloc.dart';

enum OwnerAuthStatus { initial, loading, otpSent, loginVerified, resetOtpSent, resetTokenReceived, passwordReset, failure }

class OwnerAuthState extends Equatable {
  const OwnerAuthState({this.status = OwnerAuthStatus.initial, this.email, this.resetToken, this.errorMessage, this.loginResponse});
  final OwnerAuthStatus status;
  final String? email;
  final String? resetToken;
  final String? errorMessage;
  final Map<String, dynamic>? loginResponse;
  bool get isLoading => status == OwnerAuthStatus.loading;
  @override
  List<Object?> get props => [status, email, resetToken, errorMessage, loginResponse];
}
