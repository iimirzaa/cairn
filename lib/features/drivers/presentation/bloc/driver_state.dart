import 'package:equatable/equatable.dart';
import '../../domain/entities/driver.dart';
enum DriverViewStatus { initial,loading,success,failure }
class DriverState extends Equatable {
 const DriverState({this.status=DriverViewStatus.initial,this.items=const [],this.errorMessage,this.fieldErrors=const {},this.saving=false,this.actionMessage});
 final DriverViewStatus status; final List<Driver> items; final String? errorMessage,actionMessage; final Map<String,String> fieldErrors; final bool saving;
 DriverState copyWith({DriverViewStatus? status,List<Driver>? items,String? errorMessage,bool clearError=false,Map<String,String>? fieldErrors,bool? saving,String? actionMessage,bool clearAction=false})=>DriverState(status:status??this.status,items:items??this.items,errorMessage:clearError?null:errorMessage??this.errorMessage,fieldErrors:fieldErrors??this.fieldErrors,saving:saving??this.saving,actionMessage:clearAction?null:actionMessage??this.actionMessage);
 @override List<Object?> get props=>[status,items,errorMessage,fieldErrors,saving,actionMessage];
}
