import 'package:dio/dio.dart';
import '../../domain/entities/vehicle.dart'; import '../../domain/repositories/vehicle_repository.dart'; import '../models/vehicle_model.dart';
class VehicleRepositoryImpl implements VehicleRepository { VehicleRepositoryImpl(this._dio); final Dio _dio; static const _path='/owner/vehicles';
 List<Vehicle> _list(dynamic body){final value=body is Map?body['data']:null;if(value is! List)throw const FormatException('Invalid vehicle list response.');return value.whereType<Map>().map((e)=>VehicleModel.fromJson(Map<String,dynamic>.from(e))).where((e)=>e.id.isNotEmpty).toList();}
 Map<String,dynamic> _item(dynamic body){final value=body is Map&&body['data'] is Map?body['data']:body;if(value is! Map)throw const FormatException('Invalid vehicle response.');return Map<String,dynamic>.from(value);}
 @override Future<List<Vehicle>> getVehicles()async{final r=await _dio.get(_path);return _list(r.data);}
 @override Future<Vehicle> createVehicle(Map<String,dynamic> payload)async{final r=await _dio.post(_path,data:payload);return VehicleModel.fromJson(_item(r.data));}
 @override Future<void> updateStatus(String id,VehicleStatus status)async{await _dio.patch('$_path/$id/status',data:{'status':status.apiValue});}
}
