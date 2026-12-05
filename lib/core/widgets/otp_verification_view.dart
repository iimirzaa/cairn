import 'dart:async';

import 'package:cairn/core/rules/validation_rules.dart';
import 'package:cairn/core/theme/app_colors.dart';
import 'package:cairn/core/widgets/app_text_field.dart';
import 'package:cairn/core/widgets/auth_feedback.dart';
import 'package:cairn/core/widgets/primary_button.dart';
import 'package:cairn/core/widgets/text_link_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The single "enter the code we emailed you" panel, reused by signup, login
/// and password reset. It owns the input, the resend countdown and the keyboard
/// handling; the page only supplies what to do with the code.
class OtpVerificationView extends StatefulWidget {
  const OtpVerificationView({
    super.key,
    required this.email,
    required this.onSubmit,
    required this.onBack,
    this.onResend,
    this.isBusy = false,
    this.isResending = false,
    this.error,
    this.notice,
    this.resendCount = 0,
    this.submitLabel = 'Verify',
    this.backLabel = 'Use a different email',
    this.resendCooldown = const Duration(seconds: 60),
  });

  final String email;
  final ValueChanged<String> onSubmit;
  final VoidCallback onBack;

  /// Null hides the resend link (use when the backend has no resend for this flow).
  final VoidCallback? onResend;

  final bool isBusy;
  final bool isResending;
  final String? error;
  final String? notice;

  /// Increase this each time a new code was sent to restart the countdown.
  final int resendCount;

  final String submitLabel;
  final String backLabel;
  final Duration resendCooldown;

  @override
  State<OtpVerificationView> createState() => _OtpVerificationViewState();
}

class _OtpVerificationViewState extends State<OtpVerificationView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 0;
  bool _showError = true;

  @override
  void initState() {
    super.initState();
    _startCooldown(); // a code was just sent when this panel appears
  }

  @override
  void didUpdateWidget(OtpVerificationView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.error != widget.error) _showError = true;
    if (oldWidget.resendCount != widget.resendCount) {
      _controller.clear();
      _startCooldown();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    if (widget.onResend == null) return;
    _secondsLeft = widget.resendCooldown.inSeconds;
    if (_secondsLeft <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft = _secondsLeft > 0 ? _secondsLeft - 1 : 0);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  void _submit() {
    if (widget.isBusy) return;
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(_controller.text.trim());
  }

  String get _clock =>
      '${_secondsLeft ~/ 60}:${(_secondsLeft % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final canResend = widget.onResend != null &&
        _secondsLeft == 0 &&
        !widget.isBusy &&
        !widget.isResending;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              style: TextStyle(
                fontSize: 13.sp,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
              children: [
                TextSpan(text: 'We sent a ${ValidationRules.otpLength}-digit code to '),
                TextSpan(
                  text: widget.email,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const TextSpan(text: '. It can take a minute to arrive, so check your spam folder too.'),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          AppTextField(
            label: 'Verification code',
            hint: '0' * ValidationRules.otpLength,
            controller: _controller,
            autofocus: true,
            readOnly: widget.isBusy,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            textAlign: TextAlign.center,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(ValidationRules.otpLength),
            ],
            textStyle: TextStyle(
              fontSize: 22.sp,
              letterSpacing: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            validator: ValidationRules.otp,
            serverError: _showError ? widget.error : null,
            onChanged: (_) {
              if (_showError && widget.error != null) setState(() => _showError = false);
            },
            onSubmitted: (_) => _submit(),
          ),
          if (widget.notice != null) ...[
            SizedBox(height: 12.h),
            AuthFeedback(message: widget.notice!, isError: false),
          ],
          SizedBox(height: 16.h),
          PrimaryButton(
            label: widget.submitLabel,
            isLoading: widget.isBusy,
            onPressed: _submit,
          ),
          SizedBox(height: 12.h),
          if (widget.onResend != null)
            Center(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    "Didn't get the code? ",
                    style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
                  ),
                  if (_secondsLeft > 0)
                    Text(
                      'Resend in $_clock',
                      style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
                    )
                  else
                    TextLinkButton(
                      label: widget.isResending ? 'Sending…' : 'Resend code',
                      onPressed: canResend ? widget.onResend : null,
                    ),
                ],
              ),
            ),
          SizedBox(height: 4.h),
          Center(
            child: TextLinkButton(
              label: widget.backLabel,
              icon: Icons.arrow_back,
              onPressed: widget.isBusy ? null : widget.onBack,
            ),
          ),
        ],
      ),
    );
  }
}
