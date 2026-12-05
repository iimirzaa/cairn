import 'package:cairn/core/rules/validation_rules.dart';
import 'package:cairn/core/theme/app_colors.dart';
import 'package:cairn/core/multi_screen_widgets/feedback/auth_feedback.dart';
import 'package:cairn/core/multi_screen_widgets/feedback/info_banner.dart';
import 'package:cairn/core/multi_screen_widgets/buttons/primary_button.dart';
import 'package:cairn/features/authentication/presentation/bloc/owner_auth_bloc.dart';
import 'package:cairn/features/authentication/presentation/screens/owner_forgot_password_page.dart';
import 'package:cairn/features/authentication/presentation/screens/signup.dart';
import 'package:cairn/features/authentication/presentation/widgets/signup_header.dart';
import 'package:cairn/features/authentication/presentation/widgets/signup_sidebar.dart';
import 'package:cairn/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OwnerLoginPage extends StatelessWidget {
  const OwnerLoginPage({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<OwnerAuthBloc>(),
    child: const _OwnerLoginView(),
  );
}

class _OwnerLoginView extends StatefulWidget {
  const _OwnerLoginView();
  @override
  State<_OwnerLoginView> createState() => _OwnerLoginViewState();
}

class _OwnerLoginViewState extends State<_OwnerLoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _otp = TextEditingController();
  bool _showPassword = false;

  @override
<<<<<<< HEAD
  void dispose() {
    _email.dispose();
    _password.dispose();
    _otp.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    context.read<OwnerAuthBloc>().add(
      OwnerLoginSubmitted(_email.text.trim(), _password.text),
    );
=======
  void dispose() { _email.dispose(); _password.dispose(); _otp.dispose(); super.dispose(); }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    context.read<OwnerAuthBloc>().add(OwnerLoginSubmitted(_email.text.trim(), _password.text));
>>>>>>> ffe0562f68c2a3d38087ff8c10011c3cc345c87a
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OwnerAuthBloc, OwnerAuthState>(
      listener: (context, state) {},
      builder: (context, state) => Scaffold(
        backgroundColor: Colors.white,
<<<<<<< HEAD
        body: Column(
          children: [
            buildSignUpHeader(onHelpTap: () {}),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final showSidebar = constraints.maxWidth >= 900;
                  return Row(
                    children: [
                      if (showSidebar)
                        Expanded(
                          flex: 36,
                          child: buildSignUpSidebar(
                            headline:
                                'Clarity in the office.\nCalm on the road.',
                          ),
                        ),
                      Expanded(
                        flex: 64,
                        child: Center(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.w,
                              vertical: 32.h,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 420.w),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'FLEET OWNER',
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: .8,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      state.status == OwnerAuthStatus.otpSent
                                          ? 'Verify your email'
                                          : 'Welcome back',
                                      style: TextStyle(
                                        fontSize: 24.sp,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    Text(
                                      state.status == OwnerAuthStatus.otpSent
                                          ? 'Enter the login code sent to ${_email.text.trim()}.'
                                          : 'Log in to manage your fleet and keep the day moving.',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    SizedBox(height: 20.h),
                                    if (state.status ==
                                        OwnerAuthStatus.otpSent) ...[
                                      _AuthField(
                                        label: 'Verification code',
                                        hint: 'Enter your OTP',
                                        controller: _otp,
                                        keyboardType: TextInputType.number,
                                        validator: (v) =>
                                            ValidationRules.required(
                                              v,
                                              'Verification code',
                                            ),
                                      ),
                                    ] else ...[
                                      _AuthField(
                                        label: 'Work email',
                                        hint: 'you@company.com',
                                        controller: _email,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        validator: ValidationRules.email,
                                      ),
                                      SizedBox(height: 16.h),
                                      _AuthField(
                                        label: 'Password',
                                        hint: 'Enter your password',
                                        controller: _password,
                                        obscure: !_showPassword,
                                        suffix: TextButton(
                                          onPressed: () => setState(
                                            () =>
                                                _showPassword = !_showPassword,
                                          ),
                                          child: Text(
                                            _showPassword ? 'Hide' : 'Show',
                                          ),
                                        ),
                                        validator: (v) =>
                                            ValidationRules.required(
                                              v,
                                              'Password',
                                            ),
                                      ),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const OwnerForgotPasswordPage(),
                                            ),
                                          ),
                                          child: Text(
                                            'Forgot password?',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                    if (state.errorMessage != null) ...[
                                      SizedBox(height: 8.h),
                                      AuthFeedback(
                                        message: state.errorMessage!,
                                      ),
                                    ],
                                    if (state.isLoading) ...[
                                      SizedBox(height: 8.h),
                                      const AuthLoadingIndicator(
                                        message: 'Please wait...',
                                      ),
                                    ],
                                    SizedBox(height: 12.h),
                                    PrimaryButton(
                                      label:
                                          state.status ==
                                              OwnerAuthStatus.otpSent
                                          ? 'Verify and log in'
                                          : 'Log in to owner workspace',
                                      isLoading: state.isLoading,
                                      onPressed:
                                          state.status ==
                                              OwnerAuthStatus.otpSent
                                          ? () {
                                              if (_otp.text.trim().isNotEmpty)
                                                context
                                                    .read<OwnerAuthBloc>()
                                                    .add(
                                                      OwnerLoginOtpSubmitted(
                                                        _email.text.trim(),
                                                        _otp.text.trim(),
                                                      ),
                                                    );
                                            }
                                          : _login,
                                    ),
                                    SizedBox(height: 16.h),
                                    Center(
                                      child: _InlineLink(
                                        text:
                                            'New to carin?  Create an owner account',
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const OwnerSignupPage(),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 20.h),
                                    const InfoBanner(
                                      title: 'Are you a driver?',
                                      message:
                                          'Use the driver login with the account created by your fleet owner. Contact your owner if you need access.',
                                    ),
                                    SizedBox(height: 12.h),
                                    Center(
                                      child: Text(
                                        'Driver access is available in the Cairn Driver app.',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 11.sp,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    Center(
                                      child: Text(
                                        'Privacy policy  ·  Terms of service',
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
=======
        body: Column(children: [
          buildSignUpHeader(onHelpTap: () {}),
          Expanded(child: LayoutBuilder(builder: (context, constraints) {
            final showSidebar = constraints.maxWidth >= 900;
            return Row(children: [
              if (showSidebar) Expanded(flex: 36, child: buildSignUpSidebar(
                headline: 'Clarity in the office.\nCalm on the road.',
              )),
              Expanded(flex: 64, child: Center(child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
                child: ConstrainedBox(constraints: BoxConstraints(maxWidth: 420.w), child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('FLEET OWNER', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w700, letterSpacing: .8, color: AppColors.primary)),
                    SizedBox(height: 8.h),
                    Text(state.status == OwnerAuthStatus.otpSent ? 'Verify your email' : 'Welcome back', style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    SizedBox(height: 6.h),
                    Text(state.status == OwnerAuthStatus.otpSent ? 'Enter the login code sent to ${_email.text.trim()}.' : 'Log in to manage your fleet and keep the day moving.', style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary)),
                    SizedBox(height: 20.h),
                    if (state.status == OwnerAuthStatus.otpSent) ...[
                      _AuthField(label: 'Verification code', hint: 'Enter your OTP', controller: _otp, keyboardType: TextInputType.number, validator: (v) => ValidationRules.required(v, 'Verification code')),
                    ] else ...[
                      _AuthField(label: 'Work email', hint: 'you@company.com', controller: _email, keyboardType: TextInputType.emailAddress, validator: ValidationRules.email),
                      SizedBox(height: 16.h),
                      _AuthField(label: 'Password', hint: 'Enter your password', controller: _password, obscure: !_showPassword, suffix: TextButton(onPressed: () => setState(() => _showPassword = !_showPassword), child: Text(_showPassword ? 'Hide' : 'Show')), validator: (v) => ValidationRules.required(v, 'Password')),
                      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OwnerForgotPasswordPage())), child: Text('Forgot password?', style: TextStyle(fontSize: 12.sp, color: AppColors.primary, fontWeight: FontWeight.w600)))),
                    ],
                    if (state.errorMessage != null) ...[SizedBox(height: 8.h), AuthFeedback(message: state.errorMessage!)],
                    if (state.isLoading) ...[SizedBox(height: 8.h), const AuthLoadingIndicator(message: 'Please wait...')],
                    SizedBox(height: 12.h),
                    PrimaryButton(label: state.status == OwnerAuthStatus.otpSent ? 'Verify and log in' : 'Log in to owner workspace', isLoading: state.isLoading, onPressed: state.status == OwnerAuthStatus.otpSent ? () {
                      if (_otp.text.trim().isNotEmpty) context.read<OwnerAuthBloc>().add(OwnerLoginOtpSubmitted(_email.text.trim(), _otp.text.trim()));
                    } : _login),
                    SizedBox(height: 16.h),
                    Center(child: _InlineLink(text: 'New to carin?  Create an owner account', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OwnerSignupPage())))),
                    SizedBox(height: 20.h),
                    const InfoBanner(title: 'Are you a driver?', message: 'Use the driver login with the account created by your fleet owner. Contact your owner if you need access.'),
                    SizedBox(height: 12.h),
                    Center(child: Text('Driver access is available in the Cairn Driver app.', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 11.sp))),
                    SizedBox(height: 12.h),
                    Center(child: Text('Privacy policy  ·  Terms of service', style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary))),
                  ]),
                )),
              )))
            ]);
          }))
        ]),
>>>>>>> ffe0562f68c2a3d38087ff8c10011c3cc345c87a
      ),
    );
  }
}

<<<<<<< HEAD

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.obscure = false,
    this.suffix,
    this.validator,
  });

=======
class _AuthField extends StatelessWidget {
  const _AuthField({required this.label, required this.hint, required this.controller, this.keyboardType, this.obscure = false, this.suffix, this.validator});
>>>>>>> ffe0562f68c2a3d38087ff8c10011c3cc345c87a
  final String label, hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool obscure;
  final Widget? suffix;
  final String? Function(String?)? validator;
<<<<<<< HEAD

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 6.h),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscure,
            validator: validator,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              isDense: false,
              constraints: BoxConstraints(
                minHeight: 48.h,
              ),
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 12.sp,
                color: AppColors.textSecondary,
              ),
              errorStyle: TextStyle(
                fontSize: 12.sp,
                height: 1.2,
                color: AppColors.error,
              ),
              errorMaxLines: 2,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 12.h,
              ),
              suffixIcon: suffix,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.3,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(
                  color: AppColors.error,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(
                  color: AppColors.error,
                  width: 1.3,
                ),
              ),
            ),
          ),
        ],
      );
}


class _InlineLink extends StatelessWidget {
  const _InlineLink({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12.sp,
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
=======
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    SizedBox(height: 6.h),
    SizedBox(height: 44.h, child: TextFormField(controller: controller, keyboardType: keyboardType, obscureText: obscure, validator: validator, decoration: InputDecoration(hintText: hint, hintStyle: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary), contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h), suffixIcon: suffix, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r), borderSide: const BorderSide(color: AppColors.border)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r), borderSide: const BorderSide(color: AppColors.border)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r), borderSide: const BorderSide(color: AppColors.primary, width: 1.3))))),
  ]);
}

class _InlineLink extends StatelessWidget {
  const _InlineLink({required this.text, required this.onTap});
  final String text; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, child: Text(text, style: TextStyle(fontSize: 12.sp, color: AppColors.primary, fontWeight: FontWeight.w600)));
>>>>>>> ffe0562f68c2a3d38087ff8c10011c3cc345c87a
}
