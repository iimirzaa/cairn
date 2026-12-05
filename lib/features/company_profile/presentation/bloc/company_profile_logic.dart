import 'package:dio/dio.dart';
import '../../domain/entities/company_profile.dart';
import '../../domain/repositories/company_profile_repository.dart';

class CompanyProfileLogic {
  const CompanyProfileLogic(this._repository);
  final CompanyProfileRepository _repository;

  Future<bool> isComplete() => _repository.isProfileComplete();
  Future<CompanyProfile?> load() => _repository.getProfile();
  Future<void> save(CompanyProfile profile) => _repository.createProfile(profile);

  String message(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) return data['message'].toString();
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return 'Unable to connect. Please check your internet connection.';
      }
      return 'Unable to complete the company profile request.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Map<String, String> fieldErrors(Object error) {
    if (error is DioException && error.response?.data is Map) {
      final raw = (error.response!.data as Map)['errors'];
      if (raw is Map) {
        return raw.map((key, value) => MapEntry(key.toString(), value.toString()));
      }
    }
    return const {};
  }
}
