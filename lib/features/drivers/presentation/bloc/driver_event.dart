import 'package:equatable/equatable.dart';
import '../../domain/entities/driver.dart';
abstract class DriverEvent extends Equatable { const DriverEvent(); @override List<Object?> get props=>[]; }
class DriversRequested extends DriverEvent { const DriversRequested(); }
class DriverCreateRequested extends DriverEvent { const DriverCreateRequested(this.payload); final Map<String,dynamic> payload; @override List<Object?> get props=>[payload]; }
class DriverStatusUpdateRequested extends DriverEvent { const DriverStatusUpdateRequested(this.id,this.status); final String id; final DriverStatus status; @override List<Object?> get props=>[id,status]; }

class DriverFieldChanged extends DriverEvent { const DriverFieldChanged(this.field); final String field; @override List<Object?> get props => [field]; }
