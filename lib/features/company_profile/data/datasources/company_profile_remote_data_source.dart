import 'package:dio/dio.dart';

import '../models/company_profile_model.dart';

abstract class CompanyProfileRemoteDataSource {
  Future<bool> isProfileComplete();
  Future<Map<String, dynamic>> getProfile();
  Future<void> createProfile(CompanyProfileModel profile);
}

class ApiCompanyProfileRemoteDataSource implements CompanyProfileRemoteDataSource {
  const ApiCompanyProfileRemoteDataSource(this._dio);
  final Dio _dio;

  @override
  Future<bool> isProfileComplete() async {
    final response = await _dio.get<Map<String, dynamic>>('/owner/company-profile');
    return response.data?['profileCompleted'] == true;
  }

  @override
  Future<Map<String, dynamic>> getProfile() async {
    final response = await _dio.get<Map<String, dynamic>>('/owner/company-profile');
    final profile = response.data?['profile'];
    return profile is Map ? Map<String, dynamic>.from(profile) : <String, dynamic>{};
  }

  @override
  Future<void> createProfile(CompanyProfileModel profile) async {
    await _dio.put<void>('/owner/company-profile', data: profile.toMap());
  }
}
