import 'package:cairn/core/config/api_config.dart';
import 'package:cairn/core/network/dio_client.dart';
import 'package:cairn/core/network/auth_interceptor.dart';
import 'package:cairn/core/storage/auth_token_storage.dart';
import 'package:cairn/core/storage/auth_session_manager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:cairn/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:cairn/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:cairn/features/authentication/domain/repositories/auth_repository.dart';
import 'package:cairn/features/authentication/domain/usecase/sign_up_owner.dart';
import 'package:cairn/features/authentication/presentation/bloc/owner_signup_bloc.dart';
import 'package:cairn/features/authentication/presentation/bloc/owner_signup_logic.dart';
import 'package:cairn/features/authentication/presentation/bloc/owner_auth_bloc.dart';
import 'package:cairn/features/authentication/presentation/bloc/owner_auth_logic.dart';
import 'package:cairn/features/company_profile/data/datasources/company_profile_remote_data_source.dart';
import 'package:cairn/features/company_profile/data/repositories/company_profile_repository_impl.dart';
import 'package:cairn/features/company_profile/domain/repositories/company_profile_repository.dart';
import 'package:cairn/features/company_profile/presentation/bloc/company_profile_bloc.dart';
import 'package:cairn/features/company_profile/presentation/bloc/company_profile_logic.dart';
import 'package:cairn/features/vehicles/presentation/bloc/vehicle_bloc.dart';
import 'package:cairn/features/vehicles/presentation/bloc/vehicle_logic.dart';
import 'package:cairn/features/vehicles/domain/repositories/vehicle_repository.dart';
import 'package:cairn/features/vehicles/data/repositories/vehicle_repository_impl.dart';
import 'package:cairn/features/drivers/presentation/bloc/driver_bloc.dart';
import 'package:cairn/features/drivers/presentation/bloc/driver_logic.dart';
import 'package:cairn/features/drivers/domain/repositories/driver_repository.dart';
import 'package:cairn/features/drivers/data/repositories/driver_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

final GetIt sl = GetIt.instance;

void configureDependencies() {
  // ---------- Core ----------
  sl.registerLazySingleton<AuthTokenStorage>(
    () => AuthTokenStorage(const FlutterSecureStorage()),
  );

  sl.registerLazySingleton<AuthSessionManager>(
    () => AuthSessionManager(sl<AuthTokenStorage>()),
  );

  sl.registerLazySingleton<Dio>(
    () => DioClient.create(baseUrl: ApiConfig.baseUrl)
      ..interceptors.add(AuthInterceptor(sl<AuthTokenStorage>(), sl<AuthSessionManager>())),
  );

  // ---------- Authentication ----------
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => ApiAuthRemoteDataSource(sl<Dio>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<AuthRemoteDataSource>()),
  );
  sl.registerLazySingleton<SignUpOwner>(
    () => SignUpOwner(sl<AuthRepository>()),
  );

  sl.registerLazySingleton<CompanyProfileRemoteDataSource>(() => ApiCompanyProfileRemoteDataSource(sl<Dio>()));
  sl.registerLazySingleton<CompanyProfileRepository>(() => CompanyProfileRepositoryImpl(sl<CompanyProfileRemoteDataSource>()));
  sl.registerLazySingleton<CompanyProfileLogic>(() => CompanyProfileLogic(sl<CompanyProfileRepository>()));
  sl.registerFactory<CompanyProfileBloc>(() => CompanyProfileBloc(sl<CompanyProfileLogic>()));

  // ---------- Fleet features: independent feature BLoCs ----------
  sl.registerLazySingleton<VehicleRepository>(() => VehicleRepositoryImpl(sl<Dio>()));
  sl.registerLazySingleton<DriverRepository>(() => DriverRepositoryImpl(sl<Dio>()));
  sl.registerLazySingleton<VehicleLogic>(() => VehicleLogic(sl<VehicleRepository>()));
  sl.registerLazySingleton<DriverLogic>(() => DriverLogic(sl<DriverRepository>()));
  sl.registerFactory<VehicleBloc>(() => VehicleBloc(sl<VehicleLogic>()));
  sl.registerFactory<DriverBloc>(() => DriverBloc(sl<DriverLogic>()));

  // Feature logic is separate from BLoC event/state orchestration.
  sl.registerLazySingleton<OwnerAuthLogic>(() => OwnerAuthLogic(sl<AuthRepository>(), sl<AuthTokenStorage>(), sl<AuthSessionManager>()));
  sl.registerLazySingleton<OwnerSignupLogic>(() => OwnerSignupLogic(
    signUpOwner: sl<SignUpOwner>(), repository: sl<AuthRepository>(),
    tokenStorage: sl<AuthTokenStorage>(), session: sl<AuthSessionManager>(),
  ));
  sl.registerFactory<OwnerAuthBloc>(() => OwnerAuthBloc(sl<OwnerAuthLogic>()));
  sl.registerFactory<OwnerSignupBloc>(() => OwnerSignupBloc(sl<OwnerSignupLogic>()));
}