import '../entities/driver.dart';
abstract class DriverRepository { Future<List<Driver>> getDrivers(); Future<Driver> createDriver(Map<String,dynamic> payload); Future<void> updateStatus(String id,DriverStatus status); }
