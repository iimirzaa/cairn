import 'package:cairn/features/authentication/presentation/bloc/owner_signup_bloc.dart';
import 'package:cairn/core/theme/app_colors.dart';
import 'package:cairn/core/theme/app_colors.dart';
import 'package:cairn/core/multi_screen_widgets/feedback/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OwnerOtpPage extends StatefulWidget {
  const OwnerOtpPage({super.key, required this.email});
  final String email;

  @override
  State<OwnerOtpPage> createState() => _OwnerOtpPageState();
}

class _OwnerOtpPageState extends State<OwnerOtpPage> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _verify() {
    if (!_formKey.currentState!.validate()) return;
    context.read<OwnerSignupBloc>().add(OwnerOtpSubmitted(
      email: widget.email,
      otp: _otpController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OwnerSignupBloc, OwnerSignupState>(
      listener: (context, state) {
        if (state.status == OwnerSignupStatus.verified) {
          showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Email verified'),
              content: Text('Welcome, ${(state.user?['fullName']?.toString().isNotEmpty ?? false) ? state.user!['fullName'] : 'there'}! Your account is ready.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  child: const Text('Continue'),
                ),
              ],
            ),
          );
        }
      },
      builder: (context, state) {
        final busy = state.isOtpLoading;
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: busy ? null : () => Navigator.of(context).pop(),
            ),
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 420.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 68.w,
                        height: 68.w,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0EBFF),
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        child: Icon(Icons.mark_email_read_outlined, color: AppColors.primary, size: 34.sp),
                      ),
                      SizedBox(height: 24.h),
                      Text('Verify your email', style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.w700)),
                      SizedBox(height: 10.h),
                      Text(
                        'We sent a verification code to ${widget.email}. Enter it below to continue.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14.sp, color: Colors.black54, height: 1.5),
                      ),
                      SizedBox(height: 28.h),
                      if (state.status == OwnerSignupStatus.otpFailure &&
                          state.errorMessage != null) ...[
                        AuthFeedback(message: state.errorMessage!),
                        SizedBox(height: 14.h),
                      ],
                      if (state.infoMessage != null) ...[
                        AuthFeedback(message: state.infoMessage!, isError: false),
                        SizedBox(height: 14.h),
                      ],
                      TextFormField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 8,
                        style: TextStyle(fontSize: 22.sp, letterSpacing: 8, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Enter OTP',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(color: Color(0xFFE2E2EA)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                          ),
                        ),
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Please enter the verification code'
                            : null,
                      ),
                      SizedBox(height: 18.h),
                      if (state.status == OwnerSignupStatus.otpLoading ||
                          state.status == OwnerSignupStatus.resendingOtp) ...[
                        AuthLoadingIndicator(
                          message: state.status == OwnerSignupStatus.resendingOtp
                              ? 'Sending a new verification code...'
                              : 'Verifying your email...',
                        ),
                        SizedBox(height: 12.h),
                      ],
                      SizedBox(
                        width: double.infinity,
                        height: 44.h,
                        child: ElevatedButton(
                          onPressed: busy ? null : _verify,
                          child: const Text('Verify email'),
                        ),
                      ),
                      SizedBox(height: 18.h),
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => context.read<OwnerSignupBloc>().add(OwnerOtpResendRequested(widget.email)),
                        child: const Text("Didn't receive the code? Resend OTP"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
