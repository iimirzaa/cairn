import 'package:dio/dio.dart';
import '../../domain/entities/driver.dart';
import '../../domain/repositories/driver_repository.dart';

class DriverLogic {
  const DriverLogic(this._repository);
  final DriverRepository _repository;

  Future<List<Driver>> load() => _repository.getDrivers();
  Future<Driver> create(Map<String, dynamic> payload) => _repository.createDriver(payload);
  Future<void> updateStatus(String id, DriverStatus status) => _repository.updateStatus(id, status);

  String errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) return data['message'].toString();
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return 'Unable to connect. Check your internet connection.';
      }
    }
    return 'Something went wrong. Please try again.';
  }

  Map<String, String> fieldErrors(Object error) {
    if (error is DioException && error.response?.data is Map) {
      final raw = (error.response!.data as Map)['errors'];
      if (raw is Map) return raw.map((key, value) => MapEntry(key.toString(), value.toString()));
    }
    return const {};
  }
}
