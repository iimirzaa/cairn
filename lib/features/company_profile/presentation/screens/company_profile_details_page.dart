import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../bloc/company_profile_bloc.dart';

class CompanyProfileDetailsPage extends StatelessWidget {
  const CompanyProfileDetailsPage({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.all(22.w),
        child: BlocConsumer<CompanyProfileBloc, CompanyProfileState>(
          listener: (context, state) {
            if (state.status == CompanyProfileStatus.failure && state.message != null) {
              AppDialog.show(context,
                title: 'Unable to load company profile',
                message: state.message!,
                type: AppDialogType.error,
              );
            }
          },
          builder: (context, state) {
            if (state.status == CompanyProfileStatus.initial || state.status == CompanyProfileStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == CompanyProfileStatus.failure) {
              return Center(child: FilledButton.icon(
                onPressed: () => context.read<CompanyProfileBloc>().add(const CompanyProfileDetailsRequested()),
                icon: const Icon(Icons.refresh), label: const Text('Retry loading profile'),
              ));
            }
            final profile = state.profile;
            if (profile == null) {
              return const Center(child: Text('Company profile has not been completed.'));
            }

            final address = [
              profile.addressLine1,
              profile.addressLine2,
              profile.city,
              profile.state,
              profile.postalCode,
              profile.country,
            ].where((value) => value.trim().isNotEmpty).toList();
            final addressText = address.join(', ');

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Company profile', style: TextStyle(fontSize: 23.sp, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      SizedBox(height: 5.h),
                      Text('Your company information and registered business details.', style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary)),
                    ])),
                    OutlinedButton.icon(
                      onPressed: () => AppDialog.show(
                        context,
                        title: 'Profile editing is coming next sprint',
                        message: 'You can view your company information here. Updating these details will be enabled in the next sprint.',
                        type: AppDialogType.info,
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Edit profile'),
                    ),
                  ]),
                  SizedBox(height: 22.h),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                    child: Padding(
                      padding: EdgeInsets.all(22.w),
                      child: Row(children: [
                        Container(
                          width: 58.w, height: 58.w,
                          decoration: BoxDecoration(color: AppColors.bannerBg, borderRadius: BorderRadius.circular(14.r)),
                          child: Icon(Icons.business_rounded, color: AppColors.primary, size: 30.sp),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(profile.legalName, style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                          SizedBox(height: 5.h),
                          Text('Registered company', style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary)),
                        ])),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                          decoration: BoxDecoration(color: const Color(0xFFE8F5EE), borderRadius: BorderRadius.circular(30.r)),
                          child: Text('Profile complete', style: TextStyle(color: const Color(0xFF18764F), fontSize: 10.sp, fontWeight: FontWeight.w700)),
                        ),
                      ]),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  LayoutBuilder(builder: (context, constraints) {
                    final wide = constraints.maxWidth > 650;
                    return Wrap(spacing: 14.w, runSpacing: 14.h, children: [
                      SizedBox(width: wide ? (constraints.maxWidth - 14.w) / 2 : constraints.maxWidth,
                        child: _InfoCard(title: 'Business information', icon: Icons.domain_outlined, children: [
                          _InfoRow(label: 'Legal company name', value: profile.legalName),
                          _InfoRow(label: 'Registration number', value: profile.registrationNumber.isEmpty ? 'Not provided' : profile.registrationNumber),
                        ])),
                      SizedBox(width: wide ? (constraints.maxWidth - 14.w) / 2 : constraints.maxWidth,
                        child: _InfoCard(title: 'Fleet overview', icon: Icons.local_shipping_outlined, children: [
                          Text('${profile.fleetSize}', style: TextStyle(fontSize: 30.sp, fontWeight: FontWeight.w800, color: AppColors.primary)),
                          Text('Registered fleet capacity', style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary)),
                        ])),
                      SizedBox(width: constraints.maxWidth,
                        child: _InfoCard(title: 'Business address', icon: Icons.location_on_outlined, children: [
                          Text(addressText.isEmpty ? 'Address not provided' : addressText, style: TextStyle(fontSize: 13.sp, height: 1.5, color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                          if (profile.addressLine1.isNotEmpty) _InfoRow(label: 'Street address', value: profile.addressLine1),
                          if (profile.addressLine2.isNotEmpty) _InfoRow(label: 'Address line 2', value: profile.addressLine2),
                          _InfoRow(label: 'City', value: profile.city),
                          if (profile.state.isNotEmpty) _InfoRow(label: 'State / Province', value: profile.state),
                          if (profile.postalCode.isNotEmpty) _InfoRow(label: 'Postal code', value: profile.postalCode),
                          _InfoRow(label: 'Country', value: profile.country),
                        ])),
                    ]);
                  }),
                ],
              ),
            );
          },
        ),
      );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.icon, required this.children});
  final String title;
  final IconData icon;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
    child: Padding(padding: EdgeInsets.all(19.w), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: AppColors.primary, size: 19.sp), SizedBox(width: 9.w), Text(title, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800, color: AppColors.textPrimary))]),
      SizedBox(height: 15.h),
      ...children,
    ])),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: 10.h),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 145.w, child: Text(label, style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary))),
      Expanded(child: Text(value.isEmpty ? '—' : value, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
    ]),
  );
}
