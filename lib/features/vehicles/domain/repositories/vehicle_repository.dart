import '../entities/vehicle.dart';
abstract class VehicleRepository { Future<List<Vehicle>> getVehicles(); Future<Vehicle> createVehicle(Map<String,dynamic> payload); Future<void> updateStatus(String id,VehicleStatus status); }
