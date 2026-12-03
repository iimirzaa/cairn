import 'package:dio/dio.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';

class VehicleLogic {
  const VehicleLogic(this._repository);
  final VehicleRepository _repository;

  Future<List<Vehicle>> load() => _repository.getVehicles();
  Future<Vehicle> create(Map<String, dynamic> payload) => _repository.createVehicle(payload);
  Future<void> updateStatus(String id, VehicleStatus status) => _repository.updateStatus(id, status);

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
