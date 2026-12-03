import 'package:equatable/equatable.dart';
import '../../domain/entities/vehicle.dart';
enum VehicleViewStatus { initial, loading, success, failure }
class VehicleState extends Equatable {
 const VehicleState({this.status=VehicleViewStatus.initial,this.items=const [],this.errorMessage,this.fieldErrors=const {},this.saving=false,this.actionMessage});
 final VehicleViewStatus status; final List<Vehicle> items; final String? errorMessage,actionMessage; final Map<String,String> fieldErrors; final bool saving;
 VehicleState copyWith({VehicleViewStatus? status,List<Vehicle>? items,String? errorMessage,bool clearError=false,Map<String,String>? fieldErrors,bool? saving,String? actionMessage,bool clearAction=false}) => VehicleState(status:status??this.status,items:items??this.items,errorMessage:clearError?null:errorMessage??this.errorMessage,fieldErrors:fieldErrors??this.fieldErrors,saving:saving??this.saving,actionMessage:clearAction?null:actionMessage??this.actionMessage);
 @override List<Object?> get props => [status,items,errorMessage,fieldErrors,saving,actionMessage];
}
