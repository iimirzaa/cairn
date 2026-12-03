import 'package:equatable/equatable.dart';
import '../../domain/entities/vehicle.dart';
abstract class VehicleEvent extends Equatable { const VehicleEvent(); @override List<Object?> get props => []; }
class VehiclesRequested extends VehicleEvent { const VehiclesRequested(); }
class VehicleCreateRequested extends VehicleEvent { const VehicleCreateRequested(this.payload); final Map<String,dynamic> payload; @override List<Object?> get props => [payload]; }
class VehicleStatusUpdateRequested extends VehicleEvent { const VehicleStatusUpdateRequested(this.id,this.status); final String id; final VehicleStatus status; @override List<Object?> get props => [id,status]; }

class VehicleFieldChanged extends VehicleEvent { const VehicleFieldChanged(this.field); final String field; @override List<Object?> get props => [field]; }
