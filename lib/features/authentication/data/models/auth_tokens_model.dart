import 'package:cairn/core/error/exceptions.dart';
import 'package:cairn/core/network/api_payload.dart';
import 'package:cairn/features/authentication/domain/entities/auth_tokens.dart';

class AuthTokensModel extends AuthTokens {
  const AuthTokensModel({
    required super.accessToken,
    required super.refreshToken,
    super.companyName,
    super.role,
  });

  factory AuthTokensModel.fromMap(Map<String, dynamic> body) {
    final payload = unwrapApiData(body);
    final access = payload['accessToken']?.toString();
    final refresh = payload['refreshToken']?.toString();

    if (access == null || access.isEmpty || refresh == null || refresh.isEmpty) {
      throw const ServerException('The login response was incomplete. Please try again.');
    }

    final user = payload['user'] is Map
        ? Map<String, dynamic>.from(payload['user'] as Map)
        : <String, dynamic>{};

    return AuthTokensModel(
      accessToken: access,
      refreshToken: refresh,
      companyName: (user['companyName'] ?? payload['companyName'])?.toString(),
      role: (user['role'] ?? payload['role'])?.toString(),
    );
  }
}
