import 'package:cairn/features/authentication/presentation/bloc/owner_signup_bloc.dart';
import 'package:cairn/features/authentication/presentation/screens/owner_otp_page.dart';
import 'package:cairn/features/authentication/presentation/widgets/sign_up_footer.dart';
import 'package:cairn/features/authentication/presentation/widgets/sign_up_heading.dart';
import 'package:cairn/features/authentication/presentation/widgets/sign_up_text_fields.dart';
import 'package:cairn/features/authentication/presentation/widgets/signup_header.dart';
import 'package:cairn/features/authentication/presentation/widgets/signup_sidebar.dart';
import 'package:cairn/core/di/injection.dart';
import 'package:cairn/core/multi_screen_widgets/feedback/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OwnerSignupPage extends StatelessWidget {
  const OwnerSignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OwnerSignupBloc>(),
      child: const _OwnerSignupView(),
    );
  }
}

class _OwnerSignupView extends StatefulWidget {
  const _OwnerSignupView();
  @override
  State<_OwnerSignupView> createState() => _OwnerSignupViewState();
}

class _OwnerSignupViewState extends State<_OwnerSignupView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _company = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _company.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<OwnerSignupBloc>().add(OwnerSignupSubmitted(
      fullName: _name.text.trim(),
      companyName: _company.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      password: _password.text,
    ));
  }

  void _onStateChanged(BuildContext context, OwnerSignupState state) {
    if (state.status == OwnerSignupStatus.otpSent) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<OwnerSignupBloc>(),
          child: OwnerOtpPage(email: _email.text.trim()),
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OwnerSignupBloc, OwnerSignupState>(
      listener: _onStateChanged,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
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
                          Expanded(flex: 36, child: buildSignUpSidebar()),
                        Expanded(
                          flex: 64,
                          child: Center(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 420.w),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      buildSignUpHeading(),
                                      SizedBox(height: 20.h),
                                      buildSignUpTextFields(
                                        nameController: _name,
                                        companyController: _company,
                                        emailController: _email,
                                        phoneController: _phone,
                                        passwordController: _password,
                                        confirmPasswordController: _confirmPassword,
                                        fieldErrors: state.fieldErrors,
                                        onFieldEdited: (field) => context.read<OwnerSignupBloc>().add(
                                          OwnerSignupFieldEdited(field),
                                        ),
                                        onSubmit: _submit,
                                      ),
                                      if (state.status == OwnerSignupStatus.failure &&
                                          state.errorMessage != null) ...[
                                        SizedBox(height: 12.h),
                                        AuthFeedback(message: state.errorMessage!),
                                      ],
                                      SizedBox(height: 16.h),
                                      buildSignUpFooter(
                                        isLoading: state.isLoading,
                                        onSubmit: _submit,
                                        onLoginTap: () => Navigator.pop(context),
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
        );
      },
    );
  }
}
