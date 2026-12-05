import 'package:cairn/core/storage/auth_token_storage.dart';
import 'package:cairn/core/storage/auth_session_manager.dart';
import 'package:cairn/core/theme/app_colors.dart';
import 'package:cairn/core/di/injection.dart';
import 'package:cairn/features/vehicles/presentation/bloc/vehicle_bloc.dart';
import 'package:cairn/features/vehicles/presentation/bloc/vehicle_event.dart';
import 'package:cairn/features/vehicles/presentation/screens/vehicle_pages.dart';
import 'package:cairn/features/drivers/presentation/bloc/driver_bloc.dart';
import 'package:cairn/features/drivers/presentation/bloc/driver_event.dart';
import 'package:cairn/features/drivers/presentation/screens/driver_pages.dart';
import 'package:cairn/features/company_profile/presentation/bloc/company_profile_bloc.dart';
import 'package:cairn/features/company_profile/presentation/screens/company_profile_details_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OwnerDashboardPage extends StatefulWidget {
  const OwnerDashboardPage({super.key});

  @override
  State<OwnerDashboardPage> createState() => _OwnerDashboardPageState();
}

class _OwnerDashboardPageState extends State<OwnerDashboardPage> {
  int _selectedIndex = 0;
  String _companyName = 'Owner workspace';

  static const _items = [
    ('Overview', Icons.grid_view_rounded),
    ('Book & dispatch', Icons.calendar_month_outlined),
    ('Live fleet', Icons.location_on_outlined),
    ('Expenses', Icons.receipt_long_outlined),
    ('AI assistant', Icons.auto_awesome_outlined),
    ('Drivers', Icons.person_add_alt_1_outlined),
    ('Vehicles', Icons.local_shipping_outlined),
    ('Company profile', Icons.business_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _loadCompanyName();
  }

  Future<void> _loadCompanyName() async {
    final name = await sl<AuthTokenStorage>().companyName;
    if (mounted && name != null && name.isNotEmpty) {
      setState(() => _companyName = name);
    }
  }

  Future<void> _logout() async {
    await sl<AuthSessionManager>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final selectedTitle = _items[_selectedIndex].$1;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<VehicleBloc>()..add(const VehiclesRequested())),
        BlocProvider(create: (_) => sl<DriverBloc>()..add(const DriversRequested())),
            BlocProvider(
      create: (_) => sl<CompanyProfileBloc>(),
    ),
      ],
      child: Builder(builder: (dashboardContext) => Scaffold(
      backgroundColor: const Color(0xFFF3F7F6),
      body: Row(
        children: [
          Container(
            width: 220.w,
            color: AppColors.dark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(22.w, 20.h, 18.w, 28.h),
                  child: Row(children: [
                    Text('cairn', style: TextStyle(color: Colors.white, fontSize: 23.sp, fontWeight: FontWeight.w800)),
                    SizedBox(width: 20.w),
                    Text('OWNER WORKSPACE', style: TextStyle(color: Colors.white70, fontSize: 8.sp, fontWeight: FontWeight.w700)),
                  ]),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18.w),
                  child: Text('WORKSPACE', style: TextStyle(color: Colors.white70, fontSize: 9.sp, fontWeight: FontWeight.w700, letterSpacing: .5)),
                ),
                SizedBox(height: 12.h),
                ...List.generate(_items.length, (index) {
                  final selected = _selectedIndex == index;
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8.r),
                      onTap: () {
                        setState(() => _selectedIndex = index);
                        if (index == 5) dashboardContext.read<DriverBloc>().add(const DriversRequested());
                        if (index == 6) dashboardContext.read<VehicleBloc>().add(const VehiclesRequested());
                        if (index == 7) dashboardContext.read<CompanyProfileBloc>().add(const CompanyProfileDetailsRequested());
                      },
                      child: Container(
                        height: 42.h,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(children: [
                          Icon(_items[index].$2, size: 16.sp, color: Colors.white),
                          SizedBox(width: 10.w),
                          Expanded(child: Text(_items[index].$1, style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: selected ? FontWeight.w700 : FontWeight.w500))),
                        ]),
                      ),
                    ),
                  );
                }),
                const Spacer(),
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 8.h),
                  child: Text(_companyName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.w700)),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 18.h),
                  child: TextButton.icon(
                    onPressed: _logout,
                    icon: Icon(Icons.logout, size: 14.sp, color: Colors.white70),
                    label: Text('Sign out', style: TextStyle(color: Colors.white70, fontSize: 10.sp)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 55.h,
                  color: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 22.w),
                  child: Row(children: [
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                      decoration: BoxDecoration(color: AppColors.bannerBg, borderRadius: BorderRadius.circular(6.r)),
                      child: Text('All systems operational', style: TextStyle(color: AppColors.primary, fontSize: 9.sp, fontWeight: FontWeight.w600)),
                    ),
                    SizedBox(width: 18.w),
                    Text(_companyName, style: TextStyle(color: AppColors.textPrimary, fontSize: 10.sp, fontWeight: FontWeight.w700)),
                  ]),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(22.w),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_selectedIndex == 0 ? 'Fleet overview' : selectedTitle, style: TextStyle(fontSize: 23.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        SizedBox(height: 6.h),
                        Text(
                          _selectedIndex == 0
                              ? 'Everything you need to keep your fleet moving.'
                              : '$selectedTitle workspace',
                          style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary),
                        ),
                        SizedBox(height: 22.h),
                        Expanded(child: IndexedStack(
                          index: _selectedIndex,
                          children: [
                            _DashboardPlaceholder(title: 'Welcome to your owner workspace.'),
                            _DashboardPlaceholder(title: 'Booking and dispatch will be available here.'),
                            _DashboardPlaceholder(title: 'Live fleet will be available here.'),
                            _DashboardPlaceholder(title: 'Expenses will be available here.'),
                            _DashboardPlaceholder(title: 'AI assistant will be available here.'),
                            const DriverListPage(),
                            const VehicleListPage(),
                            const CompanyProfileDetailsPage(),
                          ],
                        )),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )));
  }
}

class _DashboardPlaceholder extends StatelessWidget {
  const _DashboardPlaceholder({required this.title});
  final String title;
  @override Widget build(BuildContext context) => Container(width: double.infinity, padding: EdgeInsets.all(20.w), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12.r)), child: Text(title, style: TextStyle(fontSize: 13.sp, color: AppColors.textPrimary, fontWeight: FontWeight.w600)));
}
