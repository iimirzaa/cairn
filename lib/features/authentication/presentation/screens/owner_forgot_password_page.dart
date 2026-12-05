import 'package:cairn/core/rules/validation_rules.dart';
import 'package:cairn/core/theme/app_colors.dart';
import 'package:cairn/core/multi_screen_widgets/feedback/auth_feedback.dart';
import 'package:cairn/core/multi_screen_widgets/buttons/primary_button.dart';
import 'package:cairn/features/authentication/presentation/bloc/owner_auth_bloc.dart';
import 'package:cairn/features/authentication/presentation/widgets/signup_header.dart';
import 'package:cairn/features/authentication/presentation/widgets/signup_sidebar.dart';
import 'package:cairn/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OwnerForgotPasswordPage extends StatelessWidget {
  const OwnerForgotPasswordPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<OwnerAuthBloc>(),
    child: const _ForgotPasswordView(),
  );
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();
  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _showPassword = false;
  String? _resetToken;
  int _step = 0; // email, otp, new password

  @override
  void dispose() { _email.dispose(); _otp.dispose(); _password.dispose(); _confirmPassword.dispose(); super.dispose(); }

  void _submit(OwnerAuthState state) {
    if (!_formKey.currentState!.validate()) return;
    final bloc = context.read<OwnerAuthBloc>();
    if (_step == 0) bloc.add(OwnerForgotPasswordSubmitted(_email.text.trim()));
    if (_step == 1) bloc.add(OwnerResetOtpSubmitted(_email.text.trim(), _otp.text.trim()));
    if (_step == 2) bloc.add(OwnerNewPasswordSubmitted(_email.text.trim(), _resetToken!, _password.text));
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<OwnerAuthBloc, OwnerAuthState>(
    listener: (context, state) {
      if (state.status == OwnerAuthStatus.resetOtpSent) setState(() => _step = 1);
      if (state.status == OwnerAuthStatus.resetTokenReceived) { _resetToken = state.resetToken; setState(() => _step = 2); }
      if (state.status == OwnerAuthStatus.passwordReset) {
        showDialog<void>(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
          title: const Text('Password updated'),
          content: const Text('Your password has been changed. You can now log in with your new password.'),
          actions: [TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('Back to login'))],
        ));
      }
    },
    builder: (context, state) => Scaffold(
      backgroundColor: Colors.white,
      body: Column(children: [
        buildSignUpHeader(onHelpTap: () {}),
        Expanded(child: LayoutBuilder(builder: (context, constraints) {
          final showSidebar = constraints.maxWidth >= 900;
          return Row(children: [
            if (showSidebar) Expanded(flex: 36, child: buildSignUpSidebar(headline: 'Clarity in the office.\nCalm on the road.')),
            Expanded(flex: 64, child: Center(child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
              child: ConstrainedBox(constraints: BoxConstraints(maxWidth: 420.w), child: Form(
                key: _formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('FLEET OWNER', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w700, letterSpacing: .8, color: AppColors.primary)),
                  SizedBox(height: 8.h),
                  Text(_title, style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  SizedBox(height: 6.h),
                  Text(_subtitle, style: TextStyle(fontSize: 12.sp, height: 1.45, color: AppColors.textSecondary)),
                  SizedBox(height: 22.h),
                  if (_step == 0) _field('Work email', 'you@company.com', _email, validator: ValidationRules.email, keyboard: TextInputType.emailAddress),
                  if (_step == 1) ...[
                    _field('Verification code', 'Enter the OTP sent to your email', _otp, validator: (v) => ValidationRules.required(v, 'Verification code'), keyboard: TextInputType.number),
                    SizedBox(height: 8.h),
                    Text('Check your inbox for the password-reset code.', style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary)),
                  ],
                  if (_step == 2) ...[
                    _field('New password', 'Enter a new password', _password, validator: ValidationRules.password, obscure: !_showPassword, suffix: TextButton(onPressed: () => setState(() => _showPassword = !_showPassword), child: Text(_showPassword ? 'Hide' : 'Show'))),
                    SizedBox(height: 16.h),
                    _field('Confirm password', 'Re-enter your new password', _confirmPassword, obscure: true, validator: (v) => v != _password.text ? 'Passwords do not match' : null),
                    SizedBox(height: 6.h),
                    Text('Use at least 8 characters, with a number and a symbol.', style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary)),
                  ],
                  if (state.errorMessage != null) ...[SizedBox(height: 12.h), AuthFeedback(message: state.errorMessage!)],
                  if (state.isLoading) ...[SizedBox(height: 12.h), AuthLoadingIndicator(message: _loadingText)],
                  SizedBox(height: 18.h),
                  PrimaryButton(label: _buttonText, isLoading: state.isLoading, onPressed: () => _submit(state)),
                  SizedBox(height: 14.h),
                  Center(child: TextButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, size: 15), label: Text('Back to login', style: TextStyle(fontSize: 12.sp, color: AppColors.primary, fontWeight: FontWeight.w600)))),
                  SizedBox(height: 12.h),
                  Center(child: Text('Privacy policy  ·  Terms of service', style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary))),
                ]),
              )),
            )))
          ]);
        }))
      ]),
    ),
  );

  String get _title => ['Forgot your password?', 'Check your email', 'Create a new password'][_step];
  String get _subtitle => [
    'Enter the work email associated with your owner account. We’ll send you a password-reset code.',
    'Enter the verification code we sent to ${_email.text.trim()}.',
    'Choose a new password for your Cairn owner account.',
  ][_step];
  String get _buttonText => ['Send reset code', 'Verify code', 'Update password'][_step];
  String get _loadingText => ['Sending your reset code...', 'Verifying your code...', 'Updating your password...'][_step];

  Widget _field(String label, String hint, TextEditingController controller, {String? Function(String?)? validator, TextInputType? keyboard, bool obscure = false, Widget? suffix}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    SizedBox(height: 6.h),
    SizedBox(height: 44.h, child: TextFormField(controller: controller, validator: validator, keyboardType: keyboard, obscureText: obscure, decoration: InputDecoration(hintText: hint, hintStyle: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary), contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h), suffixIcon: suffix, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r), borderSide: const BorderSide(color: AppColors.border)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r), borderSide: const BorderSide(color: AppColors.border)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r), borderSide: const BorderSide(color: AppColors.primary, width: 1.3))))),
  ]);
}
