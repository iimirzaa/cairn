part of 'owner_auth_bloc.dart';

abstract class OwnerAuthEvent extends Equatable {
  const OwnerAuthEvent();
  @override
  List<Object?> get props => [];
}

class OwnerLoginSubmitted extends OwnerAuthEvent {
  const OwnerLoginSubmitted(this.email, this.password);
  final String email, password;
  @override
  List<Object?> get props => [email, password];
}
class OwnerLoginOtpSubmitted extends OwnerAuthEvent {
  const OwnerLoginOtpSubmitted(this.email, this.otp);
  final String email, otp;
  @override
  List<Object?> get props => [email, otp];
}
class OwnerForgotPasswordSubmitted extends OwnerAuthEvent {
  const OwnerForgotPasswordSubmitted(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}
class OwnerResetOtpSubmitted extends OwnerAuthEvent {
  const OwnerResetOtpSubmitted(this.email, this.otp);
  final String email, otp;
  @override
  List<Object?> get props => [email, otp];
}
class OwnerNewPasswordSubmitted extends OwnerAuthEvent {
  const OwnerNewPasswordSubmitted(this.email, this.token, this.password);
  final String email, token, password;
  @override
  List<Object?> get props => [email, token, password];
}
