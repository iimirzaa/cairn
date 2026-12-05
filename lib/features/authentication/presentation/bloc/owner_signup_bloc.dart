import 'package:cairn/core/error/failures.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'owner_signup_logic.dart';

part 'owner_signup_event.dart';
part 'owner_signup_state.dart';

class OwnerSignupBloc extends Bloc<OwnerSignupEvent, OwnerSignupState> {
  OwnerSignupBloc(this._logic) : super(const OwnerSignupState()) {
    on<OwnerSignupSubmitted>(_onSignup);
    on<OwnerSignupFieldEdited>(_onFieldEdited);
    on<OwnerOtpSubmitted>(_onVerifyOtp);
    on<OwnerOtpResendRequested>(_onResendOtp);
  }
  final OwnerSignupLogic _logic;

  Future<void> _onSignup(OwnerSignupSubmitted event, Emitter<OwnerSignupState> emit) async {
    emit(const OwnerSignupState(status: OwnerSignupStatus.loading));
    try {
      await _logic.signUp(fullName: event.fullName, companyName: event.companyName,
        email: event.email, phone: event.phone, password: event.password);
      emit(OwnerSignupState(status: OwnerSignupStatus.otpSent, email: event.email));
    } on ValidationFailure catch (error) {
      emit(OwnerSignupState(status: OwnerSignupStatus.failure, fieldErrors: error.fieldErrors));
    } on Failure catch (error) {
      emit(OwnerSignupState(status: OwnerSignupStatus.failure, errorMessage: error.message));
    } catch (_) {
      emit(const OwnerSignupState(status: OwnerSignupStatus.failure,
        errorMessage: 'Something went wrong. Please try again.'));
    }
  }

  Future<void> _onVerifyOtp(OwnerOtpSubmitted event, Emitter<OwnerSignupState> emit) async {
    emit(OwnerSignupState(status: OwnerSignupStatus.otpLoading, email: event.email));
    try {
      final user = await _logic.verifyOtp(event.email, event.otp);
      emit(OwnerSignupState(status: OwnerSignupStatus.verified, email: event.email, user: user));
    } on Failure catch (error) {
      emit(OwnerSignupState(status: OwnerSignupStatus.otpFailure, email: event.email, errorMessage: error.message));
    } catch (_) {
      emit(OwnerSignupState(status: OwnerSignupStatus.otpFailure, email: event.email,
        errorMessage: 'Unable to verify OTP. Please try again.'));
    }
  }

  Future<void> _onResendOtp(OwnerOtpResendRequested event, Emitter<OwnerSignupState> emit) async {
    emit(OwnerSignupState(status: OwnerSignupStatus.resendingOtp, email: event.email));
    try {
      await _logic.resendOtp(event.email);
      emit(OwnerSignupState(status: OwnerSignupStatus.otpResent, email: event.email,
        infoMessage: 'A new verification code has been sent.'));
    } on Failure catch (error) {
      emit(OwnerSignupState(status: OwnerSignupStatus.otpFailure, email: event.email, errorMessage: error.message));
    } catch (_) {
      emit(OwnerSignupState(status: OwnerSignupStatus.otpFailure, email: event.email,
        errorMessage: 'Unable to resend the code. Please try again.'));
    }
  }

  void _onFieldEdited(OwnerSignupFieldEdited event, Emitter<OwnerSignupState> emit) {
    if (!state.fieldErrors.containsKey(event.field)) return;
    final errors = Map<String, String>.from(state.fieldErrors)..remove(event.field);
    emit(OwnerSignupState(status: state.status, email: state.email, fieldErrors: errors));
  }
}
