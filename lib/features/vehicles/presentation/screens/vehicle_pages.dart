import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../shared/presentation/widgets/feature_widgets.dart';
import '../../domain/entities/vehicle.dart';
import '../bloc/vehicle_bloc.dart';
import '../bloc/vehicle_event.dart';
import '../bloc/vehicle_state.dart';
import 'vehicle_form_page.dart';

class VehicleListPage extends StatelessWidget {
  const VehicleListPage({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.all(22.w),
        child: Column(children: [
          FeaturePageHeader(
            title: 'Vehicles',
            subtitle: 'Manage registered vehicles and maintenance status.',
            action: FilledButton.icon(
              onPressed: () async {
                // Preserve the dashboard-scoped VehicleBloc in the new route.
                final vehicleBloc = context.read<VehicleBloc>();
                final created = await Navigator.push<bool>(context,
                  MaterialPageRoute(builder: (_) => BlocProvider.value(
                    value: vehicleBloc,
                    child: const AddVehiclePage(),
                  )));
                if (created == true && context.mounted) {
                  context.read<VehicleBloc>().add(const VehiclesRequested());
                }
              },
              icon: const Icon(Icons.add), label: const Text('Add vehicle'),
            ),
          ),
          SizedBox(height: 18.h),
          Expanded(child: BlocConsumer<VehicleBloc, VehicleState>(
            listener: (context, state) {
              if (state.errorMessage != null && !state.saving && state.status == VehicleViewStatus.failure) {
                AppDialog.show(context, title: 'Vehicle request failed',
                  message: state.errorMessage!, type: AppDialogType.error);
              }
            },
            builder: (context, state) {
              if (state.status == VehicleViewStatus.initial ||
                  (state.status == VehicleViewStatus.loading && state.items.isEmpty)) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.status == VehicleViewStatus.failure && state.items.isEmpty) {
                return FeatureError(state.errorMessage ?? 'Unable to load vehicles',
                  onRetry: () => context.read<VehicleBloc>().add(const VehiclesRequested()));
              }
              if (state.items.isEmpty) {
                return const Center(child: Text('No vehicles found. Add your first vehicle to get started.'));
              }
              return Card(child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Registration')),
                    DataColumn(label: Text('Make & model')),
                    DataColumn(label: Text('Type')),
                    DataColumn(label: Text('Seats')),
                    DataColumn(label: Text('Status')),
                  ],
                  rows: state.items.map((vehicle) => DataRow(cells: [
                    DataCell(Text(vehicle.registrationNumber)),
                    DataCell(Text(vehicle.makeAndModel)),
                    DataCell(Text(vehicle.vehicleType)),
                    DataCell(Text('${vehicle.seatingCapacity}')),
                    DataCell(DropdownButton<VehicleStatus>(
                      value: vehicle.status,
                      items: VehicleStatus.values.map((status) => DropdownMenuItem(
                        value: status, child: Text(status.label),
                      )).toList(),
                      onChanged: (status) {
                        if (status != null) context.read<VehicleBloc>().add(
                          VehicleStatusUpdateRequested(vehicle.id, status));
                      },
                    )),
                  ])).toList(),
                ),
              ));
            },
          )),
        ]),
      );
}
