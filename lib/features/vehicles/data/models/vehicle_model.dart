import '../../domain/entities/vehicle.dart';

class VehicleModel extends Vehicle {
  const VehicleModel({required super.id, required super.registrationNumber, required super.makeAndModel,
    required super.vehicleType, required super.modelYear, required super.seatingCapacity,
    required super.currentOdometerKm, required super.status, super.lastServiceDate, super.insuranceExpiryDate});

  factory VehicleModel.fromJson(Map<String, dynamic> json) => VehicleModel(
    id: (json['_id'] ?? json['id'] ?? '').toString(),
    registrationNumber: (json['registrationNumber'] ?? '').toString(),
    makeAndModel: (json['makeAndModel'] ?? '').toString(),
    vehicleType: (json['vehicleType'] ?? '').toString(),
    modelYear: (json['modelYear'] as num?)?.toInt() ?? 0,
    seatingCapacity: (json['seatingCapacity'] as num?)?.toInt() ?? 0,
    currentOdometerKm: (json['currentOdometerKm'] as num?)?.toInt() ?? 0,
    status: VehicleStatusX.fromApi(json['status']),
    lastServiceDate: DateTime.tryParse((json['lastServiceDate'] ?? '').toString()),
    insuranceExpiryDate: DateTime.tryParse((json['insuranceExpiryDate'] ?? '').toString()),
  );
}
