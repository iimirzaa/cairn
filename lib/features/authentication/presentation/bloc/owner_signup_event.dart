part of 'owner_signup_bloc.dart';

abstract class OwnerSignupEvent extends Equatable {
  const OwnerSignupEvent();
  @override
  List<Object?> get props => [];
}

class OwnerSignupSubmitted extends OwnerSignupEvent {
  const OwnerSignupSubmitted({required this.fullName, required this.companyName,
    required this.email, required this.phone, required this.password});
  final String fullName, companyName, email, phone, password;
  @override
  List<Object?> get props => [fullName, companyName, email, phone, password];
}

class OwnerSignupFieldEdited extends OwnerSignupEvent {
  const OwnerSignupFieldEdited(this.field);
  final String field;
  @override
  List<Object?> get props => [field];
}

class OwnerOtpSubmitted extends OwnerSignupEvent {
  const OwnerOtpSubmitted({required this.email, required this.otp});
  final String email, otp;
  @override
  List<Object?> get props => [email, otp];
}

class OwnerOtpResendRequested extends OwnerSignupEvent {
  const OwnerOtpResendRequested(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}
