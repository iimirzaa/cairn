import '../../domain/entities/driver.dart';
class DriverModel extends Driver {
  const DriverModel({required super.id, required super.fullName, required super.phone, required super.status,
    super.email, super.licenseNumber, super.licenseExpiryDate});
  factory DriverModel.fromJson(Map<String, dynamic> json) => DriverModel(
    id: (json['_id'] ?? json['id'] ?? '').toString(), fullName: (json['fullName'] ?? '').toString(),
    phone: (json['phone'] ?? '').toString(), email: (json['email'] ?? '').toString(),
    licenseNumber: (json['licenseNumber'] ?? '').toString(), status: DriverStatusX.fromApi(json['status']),
    licenseExpiryDate: DateTime.tryParse((json['licenseExpiryDate'] ?? '').toString()));
}
