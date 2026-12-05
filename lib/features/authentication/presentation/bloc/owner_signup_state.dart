part of 'owner_signup_bloc.dart';

enum OwnerSignupStatus {
  initial, loading, otpSent, otpResent, otpLoading, resendingOtp, otpFailure, verified, failure,
}

class OwnerSignupState extends Equatable {
  const OwnerSignupState({this.status = OwnerSignupStatus.initial, this.email,
    this.user, this.errorMessage, this.infoMessage, this.fieldErrors = const {}});

  final OwnerSignupStatus status;
  final String? email;
  final Map<String, dynamic>? user;
  final String? errorMessage;
  final String? infoMessage;
  final Map<String, String> fieldErrors;

  bool get isLoading => status == OwnerSignupStatus.loading;
  bool get isOtpLoading => status == OwnerSignupStatus.otpLoading ||
      status == OwnerSignupStatus.resendingOtp;

  @override
  List<Object?> get props => [status, email, user, errorMessage, infoMessage, fieldErrors];
}
