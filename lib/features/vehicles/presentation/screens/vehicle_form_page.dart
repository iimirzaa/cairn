import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../shared/presentation/widgets/feature_widgets.dart';
import '../../domain/entities/vehicle.dart';
import '../bloc/vehicle_bloc.dart';
import '../bloc/vehicle_event.dart';
import '../bloc/vehicle_state.dart';

class AddVehiclePage extends StatefulWidget {
  const AddVehiclePage({super.key});
  @override
  State<AddVehiclePage> createState() => _AddVehiclePageState();
}

class _AddVehiclePageState extends State<AddVehiclePage> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = List.generate(6, (_) => TextEditingController());
  VehicleStatus _status = VehicleStatus.available;
  DateTime? _lastServiceDate;
  DateTime? _insuranceExpiryDate;
  bool _submitted = false;

  @override
  void dispose() {
    for (final controller in _controllers) { controller.dispose(); }
    super.dispose();
  }

  String? _required(String? value, {int min = 2, int max = 100}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'This field is required.';
    if (text.length < min || text.length > max) return 'Enter between $min and $max characters.';
    return null;
  }

  String? _number(String? value, {required int min, required int max, required String message}) {
    final n = int.tryParse(value?.trim() ?? '');
    return n == null || n < min || n > max ? message : null;
  }

  Future<DateTime?> _pickDate(DateTime? current) => showDatePicker(
    context: context, initialDate: current ?? DateTime.now(),
    firstDate: DateTime(1990), lastDate: DateTime(2100),
  );

  void _save() {
    if (_submitted || !_formKey.currentState!.validate()) return;
    _submitted = true;
    context.read<VehicleBloc>().add(VehicleCreateRequested({
      'registrationNumber': _controllers[0].text.trim(),
      'makeAndModel': _controllers[1].text.trim(),
      'vehicleType': _controllers[2].text.trim(),
      'modelYear': int.parse(_controllers[3].text),
      'seatingCapacity': int.parse(_controllers[4].text),
      'currentOdometerKm': int.parse(_controllers[5].text),
      'status': _status.apiValue,
      'lastServiceDate': _lastServiceDate?.toIso8601String(),
      'insuranceExpiryDate': _insuranceExpiryDate?.toIso8601String(),
    }));
  }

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

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF3F7F6),
    appBar: AppBar(title: const Text('Add a vehicle')),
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
            Text('Workspace  /  Vehicles  /  Add vehicle', style: TextStyle(fontSize: 10.sp, color: AppColors.textSecondary)),
            SizedBox(height: 18.h),
            Text('Add a vehicle', style: TextStyle(fontSize: 25.sp, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            SizedBox(height: 5.h),
            Text('Register a vehicle for your company fleet.', style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary)),
            SizedBox(height: 20.h),
            Wrap(crossAxisAlignment: WrapCrossAlignment.start, spacing: gap, runSpacing: 16.h, children: [
              SizedBox(width: mainWidth, child: Card(
                elevation: 0, color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r)),
                child: Padding(padding: EdgeInsets.all(22.w), child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Vehicle details', style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    SizedBox(height: 12.h),
                    Wrap(spacing: 16.w, runSpacing: 2.h, children: [
                      SizedBox(width: fieldWidth, child: FeatureTextField(controller: _controllers[0], label: 'Registration number', hint: 'e.g. ABC-123', serverError: context.watch<VehicleBloc>().state.fieldErrors['registrationNumber'], onChanged: (_) => context.read<VehicleBloc>().add(const VehicleFieldChanged('registrationNumber')), validator: (v) => _required(v, max: 20))),
                      SizedBox(width: fieldWidth, child: FeatureTextField(controller: _controllers[1], label: 'Make and model', hint: 'e.g. Toyota Hiace', serverError: context.watch<VehicleBloc>().state.fieldErrors['makeAndModel'], onChanged: (_) => context.read<VehicleBloc>().add(const VehicleFieldChanged('makeAndModel')), validator: (v) => _required(v, max: 100))),
                      SizedBox(width: fieldWidth, child: FeatureTextField(controller: _controllers[2], label: 'Vehicle type', hint: 'e.g. Van, Truck, Bus', serverError: context.watch<VehicleBloc>().state.fieldErrors['vehicleType'], onChanged: (_) => context.read<VehicleBloc>().add(const VehicleFieldChanged('vehicleType')), validator: (v) => _required(v, max: 60))),
                      SizedBox(width: fieldWidth, child: FeatureTextField(controller: _controllers[3], label: 'Model year', hint: 'YYYY', keyboardType: TextInputType.number, serverError: context.watch<VehicleBloc>().state.fieldErrors['modelYear'], onChanged: (_) => context.read<VehicleBloc>().add(const VehicleFieldChanged('modelYear')), validator: (v) => _number(v, min: 1950, max: DateTime.now().year + 1, message: 'Enter a valid model year.'))),
                      SizedBox(width: fieldWidth, child: FeatureTextField(controller: _controllers[4], label: 'Seating capacity', hint: 'e.g. 15', keyboardType: TextInputType.number, serverError: context.watch<VehicleBloc>().state.fieldErrors['seatingCapacity'], onChanged: (_) => context.read<VehicleBloc>().add(const VehicleFieldChanged('seatingCapacity')), validator: (v) => _number(v, min: 1, max: 200, message: 'Enter a capacity between 1 and 200.'))),
                      SizedBox(width: fieldWidth, child: FeatureTextField(controller: _controllers[5], label: 'Current odometer (km)', hint: 'e.g. 45000', keyboardType: TextInputType.number, serverError: context.watch<VehicleBloc>().state.fieldErrors['currentOdometerKm'], onChanged: (_) => context.read<VehicleBloc>().add(const VehicleFieldChanged('currentOdometerKm')), validator: (v) => _number(v, min: 0, max: 100000000, message: 'Enter a valid odometer value.'))),
                    ]),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Padding(padding: EdgeInsets.only(bottom: 6.h, left: 1.w), child: Text('Vehicle status', style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
                      DropdownButtonFormField<VehicleStatus>(
                      value: _status,
                      decoration: const InputDecoration(hintText: 'Select vehicle status'),
                      items: VehicleStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
                      onChanged: (v) => setState(() => _status = v ?? VehicleStatus.available),
                    ),
                    ]),
                    SizedBox(height: 8.h),
                    Wrap(spacing: 12.w, runSpacing: 8.h, children: [
                      OutlinedButton.icon(onPressed: () async { final d = await _pickDate(_lastServiceDate); if (d != null) setState(() => _lastServiceDate = d); }, icon: const Icon(Icons.calendar_month), label: Text('Last service: ${_lastServiceDate?.toLocal().toString().split(' ').first ?? 'Not set'}')),
                      OutlinedButton.icon(onPressed: () async { final d = await _pickDate(_insuranceExpiryDate); if (d != null) setState(() => _insuranceExpiryDate = d); }, icon: const Icon(Icons.event_available), label: Text('Insurance expiry: ${_insuranceExpiryDate?.toLocal().toString().split(' ').first ?? 'Not set'}')),
                    ]),
                    SizedBox(height: 18.h),
                    BlocConsumer<VehicleBloc, VehicleState>(
                      listener: (context, state) async {
                        if (!_submitted || state.saving) return;
                        if (state.actionMessage != null) {
                          _submitted = false;
                          await AppDialog.show(context, title: 'Vehicle created', message: state.actionMessage!, type: AppDialogType.success, actionLabel: 'Back to vehicles');
                          if (context.mounted) Navigator.pop(context, true);
                        } else if (state.errorMessage != null) {
                          _submitted = false;
                          await AppDialog.show(context, title: 'Unable to create vehicle', message: state.errorMessage!, type: AppDialogType.error);
                        }
                      },
                      builder: (context, state) => Row(children: [
                        OutlinedButton(onPressed: state.saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
                        SizedBox(width: 12.w),
                        Expanded(child: FilledButton(
                          onPressed: state.saving ? null : _save,
                          child: state.saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Create vehicle'),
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
                    Text('Company fleet management', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    SizedBox(height: 6.h),
                    Text('Only authorized company owners can register and manage fleet vehicles.', style: TextStyle(fontSize: 10.sp, height: 1.45, color: AppColors.textSecondary)),
                  ]),
                ),
                SizedBox(height: 14.h),
                Card(elevation: 0, color: Colors.white, child: Padding(padding: EdgeInsets.all(17.w), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('What happens next', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  SizedBox(height: 14.h),
                  _next('1', 'Vehicle registered', 'The vehicle is saved under your company.'),
                  _next('2', 'Fleet status recorded', 'Its current availability is recorded.'),
                  _next('3', 'Ready for operations', 'Use the vehicle in your fleet workflows.'),
                ]))),
              ])),
            ]),
          ],
        ))),
      );
    }),
  );
}
