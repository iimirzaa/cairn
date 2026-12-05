import 'package:cairn/core/storage/auth_session_manager.dart';
import 'package:cairn/features/authentication/presentation/screens/owner_login_page.dart';
import 'package:cairn/features/dashboard/presentation/screens/owner_dashboard_page.dart';
import 'package:cairn/core/di/injection.dart';
import 'package:cairn/core/theme/app_theme.dart';
import 'package:cairn/core/widgets/app_dialog.dart';
import 'package:cairn/features/company_profile/presentation/bloc/company_profile_bloc.dart';
import 'package:cairn/features/company_profile/presentation/screens/company_profile_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OwnerApp extends StatelessWidget {
  const OwnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(1440, 900),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp(
        title: 'Cairn',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _OwnerAuthGate(),
      ),
    );
  }
}

class _OwnerAuthGate extends StatefulWidget {
  const _OwnerAuthGate();

  @override
  State<_OwnerAuthGate> createState() => _OwnerAuthGateState();
}

class _OwnerAuthGateState extends State<_OwnerAuthGate> with WidgetsBindingObserver {
  final _session = sl<AuthSessionManager>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _session.addListener(_onSessionChanged);
    _session.restoreSession();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _session.validateOnResume();
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_session.status) {
      case AuthSessionStatus.checking:
        return const _SessionStatusPage(
          title: 'Securing your workspace',
          message: 'Verifying your session. Please wait.',
          showProgress: true,
        );
      case AuthSessionStatus.authenticated:
        return const _CompanyProfileGate();
      case AuthSessionStatus.unauthenticated:
        return const OwnerLoginPage();
      case AuthSessionStatus.unavailable:
        return _SessionStatusPage(
          title: 'Unable to verify your session',
          message: 'Your workspace is locked until we can securely verify your session. Check your connection and try again.',
          onRetry: () => _session.restoreSession(),
        );
    }
  }
}

class _CompanyProfileGate extends StatelessWidget {
  const _CompanyProfileGate();

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<CompanyProfileBloc>()..add(const CompanyProfileCheckRequested()),
    child: BlocListener<CompanyProfileBloc, CompanyProfileState>(
      listenWhen: (previous, current) => previous.status == CompanyProfileStatus.submitting && current.status == CompanyProfileStatus.complete,
      listener: (context, state) {
        AppDialog.show(context, title: 'Company profile created', message: 'Your company information has been saved. Your owner workspace is ready.', type: AppDialogType.success, actionLabel: 'Open workspace');
      },
      child: BlocBuilder<CompanyProfileBloc, CompanyProfileState>(
      builder: (context, state) {
        if (state.status == CompanyProfileStatus.complete) return const OwnerDashboardPage();
        if (state.status == CompanyProfileStatus.needsSetup || state.status == CompanyProfileStatus.submitting) {
          return const CompanyProfilePage();
        }
        if (state.status == CompanyProfileStatus.failure) {
          return Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(state.message ?? 'Unable to verify company profile.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => context.read<CompanyProfileBloc>().add(const CompanyProfileCheckRequested()), child: const Text('Try again')),
          ]))));
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    ),
    ),
  );
}

class _SessionStatusPage extends StatelessWidget {
  const _SessionStatusPage({
    required this.title,
    required this.message,
    this.showProgress = false,
    this.onRetry,
  });

  final String title;
  final String message;
  final bool showProgress;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showProgress) ...[
                    const CircularProgressIndicator(),
                    const SizedBox(height: 24),
                  ] else ...[
                    const Icon(Icons.lock_outline, size: 42),
                    const SizedBox(height: 20),
                  ],
                  Text(title, textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Text(message, textAlign: TextAlign.center),
                  if (onRetry != null) ...[
                    const SizedBox(height: 22),
                    FilledButton(onPressed: onRetry, child: const Text('Try again')),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
}
