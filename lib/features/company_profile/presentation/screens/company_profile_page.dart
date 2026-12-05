import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../domain/entities/company_profile.dart';
import '../bloc/company_profile_bloc.dart';

class CompanyProfilePage extends StatefulWidget {
  const CompanyProfilePage({super.key});
  @override State<CompanyProfilePage> createState() => _CompanyProfilePageState();
}

class _CompanyProfilePageState extends State<CompanyProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = List.generate(9, (_) => TextEditingController());
  static const _labels = ['Legal company name', 'Address line 1', 'Address line 2 (optional)', 'City', 'State / Province (optional)', 'Postal code (optional)', 'Country', 'Fleet size', 'Registration number (optional)'];
  static const _required = {0, 1, 3, 6, 7};
  static const _fieldKeys = ['legalName','addressLine1','addressLine2','city','state','postalCode','country','fleetSize','registrationNumber'];

  @override void dispose() { for (final c in _controllers) { c.dispose(); } super.dispose(); }

  bool _submitting = false;

  void _submit() {
    if (_submitting || !_formKey.currentState!.validate()) return;
    _submitting = true;
    final fleet = int.tryParse(_controllers[7].text.trim());
    if (fleet == null || fleet < 1) { _submitting = false; return; }
    context.read<CompanyProfileBloc>().add(CompanyProfileSubmitted(CompanyProfile(
      legalName: _controllers[0].text.trim(), addressLine1: _controllers[1].text.trim(),
      addressLine2: _controllers[2].text.trim(), city: _controllers[3].text.trim(),
      state: _controllers[4].text.trim(), postalCode: _controllers[5].text.trim(),
      country: _controllers[6].text.trim(), fleetSize: fleet, registrationNumber: _controllers[8].text.trim(),
    )));
  }

  @override Widget build(BuildContext context) => BlocConsumer<CompanyProfileBloc, CompanyProfileState>(
    listener: (context, state) async {
      if (state.status == CompanyProfileStatus.complete) {
        _submitting = false;
        // Parent gate observes this state and replaces this page with the dashboard.
      }
      if (state.status == CompanyProfileStatus.failure && state.message != null) {
        _submitting = false;
        await AppDialog.show(context, title: 'Unable to save company profile', message: state.message!, type: AppDialogType.error);
      }
    },
    builder: (context, state) {
      final submitting = state.status == CompanyProfileStatus.submitting;
      return Scaffold(
        body: Center(child: SingleChildScrollView(padding: EdgeInsets.all(28.w), child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760), child: Container(
            padding: EdgeInsets.all(30.w), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18.r), boxShadow: const [BoxShadow(color: Color(0x0D102A2A), blurRadius: 28, offset: Offset(0, 10))]),
            child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Container(width: 44.w, height: 44.w, decoration: BoxDecoration(color: AppColors.bannerBg, borderRadius: BorderRadius.circular(12.r)), child: Icon(Icons.business_rounded, color: AppColors.primary, size: 23.sp)), SizedBox(width: 14.w), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Set up your company profile', style: TextStyle(fontSize: 23.sp, fontWeight: FontWeight.w800, color: AppColors.textPrimary)), SizedBox(height: 4.h), Text('A few details are required before opening your Cairn workspace.', style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary))]))]),
              SizedBox(height: 26.h),
              GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: _labels.length, gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: MediaQuery.sizeOf(context).width > 720 ? 2 : 1, crossAxisSpacing: 14.w, mainAxisSpacing: 4.h, childAspectRatio: MediaQuery.sizeOf(context).width > 720 ? 5.0 : 5.2), itemBuilder: (context, index) => Padding(padding: EdgeInsets.only(bottom: 10.h), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: EdgeInsets.only(bottom: 6.h, left: 1.w), child: Text(_labels[index], style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary))), Expanded(child: TextFormField(controller: _controllers[index], keyboardType: index == 7 ? TextInputType.number : TextInputType.text, decoration: const InputDecoration(hintText: 'Enter information'), forceErrorText: state.fieldErrors[_fieldKeys[index]], validator: (value) { final text = value?.trim() ?? ''; if (_required.contains(index) && text.isEmpty) return 'This field is required'; if (text.isNotEmpty) { final limits = {0:(2,100),1:(5,160),2:(0,160),3:(2,80),4:(0,80),5:(0,20),6:(2,80),8:(0,60)}; final limit = limits[index]; if (limit != null && (text.length < limit.$1 || text.length > limit.$2)) return 'Enter ${limit.$1 == 0 ? 'no more than ${limit.$2}' : 'between ${limit.$1} and ${limit.$2}'} characters'; } if (index == 7) { final count = int.tryParse(text); if (count == null || count < 1 || count > 100000) return 'Enter a fleet size between 1 and 100000'; } return null; }))]))),
              SizedBox(height: 18.h),
              SizedBox(width: double.infinity, height: 44.h, child: FilledButton(onPressed: submitting ? null : _submit, child: submitting ? const SizedBox(width: 19, height: 19, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Create company profile'))),
              SizedBox(height: 10.h), Center(child: Text('You can update these details later from company settings.', style: TextStyle(color: AppColors.textSecondary, fontSize: 10.sp))),
            ])),
          ),
        ))),
      );
    },
  );
}
