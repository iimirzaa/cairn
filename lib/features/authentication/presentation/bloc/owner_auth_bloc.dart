import 'package:cairn/core/error/failures.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'owner_auth_logic.dart';

part 'owner_auth_event.dart';
part 'owner_auth_state.dart';

class OwnerAuthBloc extends Bloc<OwnerAuthEvent, OwnerAuthState> {
  OwnerAuthBloc(this._logic) : super(const OwnerAuthState()) {
    on<OwnerLoginSubmitted>((event, emit) async {
      emit(const OwnerAuthState(status: OwnerAuthStatus.loading));
      try {
        await _logic.login(event.email, event.password);
        emit(OwnerAuthState(status: OwnerAuthStatus.otpSent, email: event.email));
      } catch (error) { emit(_failure(error, email: event.email)); }
    });
    on<OwnerLoginOtpSubmitted>((event, emit) async {
      emit(OwnerAuthState(status: OwnerAuthStatus.loading, email: event.email));
      try {
        final payload = await _logic.verifyLoginOtp(event.email, event.otp);
        emit(OwnerAuthState(status: OwnerAuthStatus.loginVerified, email: event.email, loginResponse: payload));
      } catch (error) { emit(_failure(error, email: event.email)); }
    });
    on<OwnerForgotPasswordSubmitted>((event, emit) async {
      emit(const OwnerAuthState(status: OwnerAuthStatus.loading));
      try {
        await _logic.forgotPassword(event.email);
        emit(OwnerAuthState(status: OwnerAuthStatus.resetOtpSent, email: event.email));
      } catch (error) { emit(_failure(error, email: event.email)); }
    });
    on<OwnerResetOtpSubmitted>((event, emit) async {
      emit(OwnerAuthState(status: OwnerAuthStatus.loading, email: event.email));
      try {
        final token = await _logic.verifyPasswordResetOtp(event.email, event.otp);
        emit(OwnerAuthState(status: OwnerAuthStatus.resetTokenReceived, email: event.email, resetToken: token));
      } catch (error) { emit(_failure(error, email: event.email)); }
    });
    on<OwnerNewPasswordSubmitted>((event, emit) async {
      emit(OwnerAuthState(status: OwnerAuthStatus.loading, email: event.email, resetToken: event.token));
      try {
        await _logic.resetPassword(event.token, event.password);
        emit(OwnerAuthState(status: OwnerAuthStatus.passwordReset, email: event.email));
      } catch (error) { emit(_failure(error, email: event.email)); }
    });
  }

  final OwnerAuthLogic _logic;

  OwnerAuthState _failure(Object error, {required String email}) {
    final message = error is Failure ? error.message : 'Something went wrong. Please try again.';
    return OwnerAuthState(status: OwnerAuthStatus.failure, email: email, errorMessage: message);
  }
}
