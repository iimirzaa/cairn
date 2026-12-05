import 'package:dio/dio.dart';
import '../../domain/entities/driver.dart'; import '../../domain/repositories/driver_repository.dart'; import '../models/driver_model.dart';
class DriverRepositoryImpl implements DriverRepository { DriverRepositoryImpl(this._dio); final Dio _dio; static const _path='/owner/drivers';
 List<Driver> _list(dynamic body){final value=body is Map?body['data']:null;if(value is! List)throw const FormatException('Invalid driver list response.');return value.whereType<Map>().map((e)=>DriverModel.fromJson(Map<String,dynamic>.from(e))).where((e)=>e.id.isNotEmpty).toList();}
 Map<String,dynamic> _item(dynamic body){final value=body is Map&&body['data'] is Map?body['data']:body;if(value is! Map)throw const FormatException('Invalid driver response.');return Map<String,dynamic>.from(value);}
 @override Future<List<Driver>> getDrivers()async{final r=await _dio.get(_path,queryParameters:{'includeArchived':true});return _list(r.data);}
 @override Future<Driver> createDriver(Map<String,dynamic> payload)async{final r=await _dio.post(_path,data:payload);return DriverModel.fromJson(_item(r.data));}
 @override Future<void> updateStatus(String id,DriverStatus status)async{await _dio.patch('$_path/$id/status',data:{'status':status.apiValue});}
}
