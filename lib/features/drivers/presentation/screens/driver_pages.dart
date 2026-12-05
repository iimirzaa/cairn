import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../shared/presentation/widgets/feature_widgets.dart';
import '../../domain/entities/driver.dart';
import '../bloc/driver_bloc.dart';
import '../bloc/driver_event.dart';
import '../bloc/driver_state.dart';
import 'driver_form_page.dart';

class DriverListPage extends StatelessWidget {
  const DriverListPage({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.all(22.w),
        child: Column(children: [
          FeaturePageHeader(
            title: 'Drivers',
            subtitle: 'Manage driver details and account status.',
            action: FilledButton.icon(
              onPressed: () async {
                // Routes pushed onto the root Navigator do not automatically
                // inherit providers that are scoped inside OwnerDashboardPage.
                // Re-expose the existing instance to the pushed route.
                final driverBloc = context.read<DriverBloc>();
                final created = await Navigator.push<bool>(context,
                  MaterialPageRoute(builder: (_) => BlocProvider.value(
                    value: driverBloc,
                    child: const AddDriverPage(),
                  )));
                if (created == true && context.mounted) {
                  context.read<DriverBloc>().add(const DriversRequested());
                }
              },
              icon: const Icon(Icons.add), label: const Text('Add driver'),
            ),
          ),
          SizedBox(height: 18.h),
          Expanded(child: BlocConsumer<DriverBloc, DriverState>(
            listener: (context, state) {
              if (state.errorMessage != null && !state.saving && state.status == DriverViewStatus.failure) {
                AppDialog.show(context, title: 'Driver request failed',
                  message: state.errorMessage!, type: AppDialogType.error);
              }
            },
            builder: (context, state) {
              if (state.status == DriverViewStatus.initial ||
                  (state.status == DriverViewStatus.loading && state.items.isEmpty)) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.status == DriverViewStatus.failure && state.items.isEmpty) {
                return FeatureError(state.errorMessage ?? 'Unable to load drivers',
                  onRetry: () => context.read<DriverBloc>().add(const DriversRequested()));
              }
              if (state.items.isEmpty) {
                return const Center(child: Text('No drivers found. Add your first driver to get started.'));
              }
              return Card(child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Driver')),
                    DataColumn(label: Text('Phone')),
                    DataColumn(label: Text('Email')),
                    DataColumn(label: Text('License')),
                    DataColumn(label: Text('Status')),
                  ],
                  rows: state.items.map((driver) => DataRow(cells: [
                    DataCell(Text(driver.fullName)),
                    DataCell(Text(driver.phone)),
                    DataCell(Text(driver.email.isEmpty ? '—' : driver.email)),
                    DataCell(Text(driver.licenseNumber.isEmpty ? '—' : driver.licenseNumber)),
                    DataCell(DropdownButton<DriverStatus>(
                      value: driver.status,
                      items: DriverStatus.values.map((status) => DropdownMenuItem(
                        value: status, child: Text(status.label),
                      )).toList(),
                      onChanged: (status) {
                        if (status != null) context.read<DriverBloc>().add(
                          DriverStatusUpdateRequested(driver.id, status));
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
