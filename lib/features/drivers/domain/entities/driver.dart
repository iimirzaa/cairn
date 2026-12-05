enum DriverStatus { active, inactive, archived }
extension DriverStatusX on DriverStatus {
  String get apiValue => name;
  String get label => name[0].toUpperCase() + name.substring(1);
  static DriverStatus fromApi(Object? value) => DriverStatus.values.firstWhere(
    (status) => status.apiValue == value, orElse: () => DriverStatus.active);
}
class Driver {
  const Driver({required this.id, required this.fullName, required this.phone, required this.status,
    this.email = '', this.licenseNumber = '', this.licenseExpiryDate});
  final String id, fullName, phone, email, licenseNumber;
  final DriverStatus status;
  final DateTime? licenseExpiryDate;
}
