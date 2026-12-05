enum VehicleStatus { available, underMaintenance }

extension VehicleStatusX on VehicleStatus {
  String get apiValue => this == VehicleStatus.available ? 'available' : 'under_maintenance';
  String get label => this == VehicleStatus.available ? 'Available' : 'Under maintenance';
  static VehicleStatus fromApi(Object? value) => value == 'under_maintenance'
      ? VehicleStatus.underMaintenance : VehicleStatus.available;
}

class Vehicle {
  const Vehicle({required this.id, required this.registrationNumber, required this.makeAndModel,
    required this.vehicleType, required this.modelYear, required this.seatingCapacity,
    required this.currentOdometerKm, required this.status, this.lastServiceDate, this.insuranceExpiryDate});
  final String id, registrationNumber, makeAndModel, vehicleType;
  final int modelYear, seatingCapacity, currentOdometerKm;
  final VehicleStatus status;
  final DateTime? lastServiceDate, insuranceExpiryDate;
}
