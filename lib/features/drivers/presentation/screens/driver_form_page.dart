import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../shared/presentation/widgets/feature_widgets.dart';
import '../../domain/entities/driver.dart';
import '../bloc/driver_bloc.dart';
import '../bloc/driver_event.dart';
import '../bloc/driver_state.dart';

class AddDriverPage extends StatefulWidget {
  const AddDriverPage({super.key});
  @override
  State<AddDriverPage> createState() => _AddDriverPageState();
}

class _AddDriverPageState extends State<AddDriverPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _license = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  DateTime? _expiry;
  DriverStatus _status = DriverStatus.active;
  bool _submitted = false;

  @override
  void dispose() {
    _name.dispose(); _phone.dispose(); _email.dispose(); _license.dispose();
    _password.dispose(); _confirmPassword.dispose();
    super.dispose();
  }

  String? _required(String? value, {int max = 80}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'This field is required.';
    if (text.length < 2 || text.length > max) return 'Enter between 2 and $max characters.';
    return null;
  }

  String? _phoneValidator(String? value) {
    final input = value?.trim() ?? '';
    if (!RegExp(r'^3\d{9}$').hasMatch(input.replaceAll(RegExp(r'\D'), ''))) return 'Enter a valid Pakistani mobile number (3XXXXXXXXX).';
    return null;
  }

  String? _emailValidator(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    return v.length <= 254 && RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)
        ? null : 'Enter a valid email address.';
  }

  String? _passwordValidator(String? value) {
    final v = value ?? '';
    if (v.length < 10 || v.length > 128) return 'Use between 10 and 128 characters.';
    if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).+$').hasMatch(v)) {
      return 'Include uppercase, lowercase, number and special character.';
    }
    return null;
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _expiry ?? now.add(const Duration(days: 365)),
      firstDate: DateTime(now.year, now.month, now.day + 1),
      lastDate: DateTime(now.year + 30),
    );
    if (date != null) setState(() => _expiry = date);
  }

  void _save() {
    if (_submitted || !_formKey.currentState!.validate()) return;
    if (_expiry == null) {
      AppDialog.show(context, title: 'Expiry date required',
        message: 'Select the driving licence expiry date before creating the driver.',
        type: AppDialogType.warning);
      return;
    }
    _submitted = true;
    context.read<DriverBloc>().add(DriverCreateRequested({
      'fullName': _name.text.trim(),
      'phone': '+92${_phone.text.replaceAll(RegExp(r'\D'), '')}',
      'email': _email.text.trim(),
      'licenseNumber': _license.text.trim(),
      'licenseExpiryDate': _expiry!.toIso8601String(),
      'password': _password.text,
      'status': _status.apiValue,
    }));
  }

  Widget _sectionTitle(String title) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Text(title, style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
  );

  Widget _field(BuildContext context, double width, Widget child) =>
      SizedBox(width: width, child: child);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF3F7F6),
    appBar: AppBar(title: const Text('Add a driver')),
    body: LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 850;
      final contentWidth = constraints.maxWidth > 1100 ? 1040.0 : constraints.maxWidth;
      final mainWidth = wide ? contentWidth * .64 : contentWidth;
      final sideWidth = wide ? contentWidth * .33 : contentWidth;
      final gap = wide ? contentWidth * .03 : 0.0;
      final fieldWidth = (mainWidth - 48.w) / (wide ? 2 : 1);
      return SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Center(child: SizedBox(width: contentWidth, child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Workspace  /  Drivers  /  Add driver', style: TextStyle(fontSize: 10.sp, color: AppColors.textSecondary)),
            SizedBox(height: 18.h),
            Text('Add a driver', style: TextStyle(fontSize: 25.sp, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            SizedBox(height: 5.h),
            Text('Create a driver account for your company.', style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary)),
            SizedBox(height: 20.h),
            Wrap(crossAxisAlignment: WrapCrossAlignment.start, spacing: gap, runSpacing: 16.h, children: [
              SizedBox(width: mainWidth, child: Card(
                elevation: 0, color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
                child: Padding(padding: EdgeInsets.all(22.w), child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _sectionTitle('Driver details'),
                    Wrap(spacing: 16.w, runSpacing: 2.h, children: [
                      _field(context, fieldWidth, FeatureTextField(controller: _name, label: 'Full name', hint: 'e.g. Ali Raza', serverError: context.watch<DriverBloc>().state.fieldErrors['fullName'], onChanged: (_) => context.read<DriverBloc>().add(const DriverFieldChanged('fullName')), validator: (v) => _required(v, max: 80))),
                      _field(context, fieldWidth, FeatureTextField(controller: _phone, label: 'Phone number', hint: '3001234567', prefixText: '+92 ', inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)], onChanged: (_) => context.read<DriverBloc>().add(const DriverFieldChanged('phone')), keyboardType: TextInputType.phone, serverError: context.watch<DriverBloc>().state.fieldErrors['phone'], validator: _phoneValidator)),
                      _field(context, fieldWidth, FeatureTextField(controller: _license, label: 'Driving licence number', hint: 'Enter licence number', serverError: context.watch<DriverBloc>().state.fieldErrors['licenseNumber'], onChanged: (_) => context.read<DriverBloc>().add(const DriverFieldChanged('licenseNumber')), validator: (v) => _required(v, max: 40))),
                      _field(
                        context,
                        fieldWidth,
                        Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(bottom: 6.h, left: 1.w),
                                child: Text(
                                  'Licence expiry date',
                                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                ),
                              ),
                              InkWell(
                                onTap: _pickExpiry,
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    hintText: 'DD / MM / YYYY',
                                    suffixIcon: Icon(Icons.calendar_month),
                                  ),
                                  child: Text(
                                    _expiry == null
                                        ? 'DD / MM / YYYY'
                                        : '${_expiry!.day.toString().padLeft(2, '0')} / ${_expiry!.month.toString().padLeft(2, '0')} / ${_expiry!.year}',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: _expiry == null ? AppColors.textSecondary : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: mainWidth - 44.w, child: FeatureTextField(controller: _email, label: 'Email address (optional)', hint: 'driver@example.com', keyboardType: TextInputType.emailAddress, serverError: context.watch<DriverBloc>().state.fieldErrors['email'], onChanged: (_) => context.read<DriverBloc>().add(const DriverFieldChanged('email')), validator: _emailValidator)),
                    ]),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.all(15.w),
                      decoration: BoxDecoration(color: const Color(0xFFE8F4F1), borderRadius: BorderRadius.circular(10.r)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Set an initial password', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        SizedBox(height: 4.h),
                        Text('The owner sets the driver’s initial password. Driver sign-in is not enabled in this sprint.', style: TextStyle(fontSize: 10.sp, color: AppColors.textSecondary)),
                        SizedBox(height: 12.h),
                        FeatureTextField(controller: _password, label: 'Initial driver password', obscureText: true, serverError: context.watch<DriverBloc>().state.fieldErrors['password'], onChanged: (_) => context.read<DriverBloc>().add(const DriverFieldChanged('password')), validator: _passwordValidator),
                        FeatureTextField(controller: _confirmPassword, label: 'Confirm initial password', obscureText: true, validator: (v) => v != _password.text ? 'Passwords do not match.' : null),
                        Align(alignment: Alignment.centerRight, child: DropdownButton<DriverStatus>(
                          value: _status, underline: const SizedBox.shrink(),
                          items: DriverStatus.values.map((s) => DropdownMenuItem(value: s, child: Text('Status: ${s.label}'))).toList(),
                          onChanged: (v) => setState(() => _status = v ?? DriverStatus.active),
                        )),
                      ]),
                    ),
                    SizedBox(height: 16.h),
                    BlocConsumer<DriverBloc, DriverState>(
                      listener: (context, state) async {
                        if (!_submitted || state.saving) return;
                        if (state.actionMessage != null) {
                          _submitted = false;
                          await AppDialog.show(context, title: 'Driver created', message: state.actionMessage!, type: AppDialogType.success, actionLabel: 'Back to drivers');
                          if (context.mounted) Navigator.pop(context, true);
                        } else if (state.errorMessage != null) {
                          _submitted = false;
                          await AppDialog.show(context, title: 'Unable to create driver', message: state.errorMessage!, type: AppDialogType.error);
                        }
                      },
                      builder: (context, state) => Row(children: [
                        OutlinedButton(onPressed: state.saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
                        SizedBox(width: 12.w),
                        Expanded(child: FilledButton(
                          onPressed: state.saving ? null : _save,
                          child: state.saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Create driver'),
                        )),
                      ]),
                    ),
                  ]),
                )),
              )),
              SizedBox(width: sideWidth, child: Column(children: [
                Container(width: double.infinity, padding: EdgeInsets.all(15.w),
                  decoration: BoxDecoration(color: const Color(0xFFE8F4F1), borderRadius: BorderRadius.circular(10.r)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Only owners can register drivers', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    SizedBox(height: 6.h),
                    Text('Drivers cannot create their own accounts. You manage their profile and access from your workspace.', style: TextStyle(fontSize: 10.sp, height: 1.45, color: AppColors.textSecondary)),
                  ]),
                ),
                SizedBox(height: 14.h),
                Card(elevation: 0, color: Colors.white, child: Padding(padding: EdgeInsets.all(17.w), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('What happens next', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  SizedBox(height: 14.h),
                  _next('1', 'Driver profile created', 'The driver is added to your company.'),
                  _next('2', 'Password securely stored', 'Your initial password is securely hashed by the server.'),
                  _next('3', 'Ready for fleet assignment', 'Assign a vehicle and trips from your workspace.'),
                ]))),
              ])),
            ]),
          ],
        ))),
      );
    }),
  );

  Widget _next(String n, String title, String detail) => Padding(
    padding: EdgeInsets.only(bottom: 13.h),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(n, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w800, color: AppColors.primary)),
      SizedBox(width: 9.w),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        SizedBox(height: 3.h),
        Text(detail, style: TextStyle(fontSize: 10.sp, color: AppColors.textSecondary, height: 1.4)),
      ])),
    ]),
  );
}
