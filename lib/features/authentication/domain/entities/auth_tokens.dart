import 'package:equatable/equatable.dart';

/// The token pair issued after the login OTP is verified.
/// It is handed straight to the session manager and never kept in bloc state.
class AuthTokens extends Equatable {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    this.companyName,
    this.role,
  });

  final String accessToken;
  final String refreshToken;
  final String? companyName;
  final String? role;

  @override
  List<Object?> get props => [accessToken, refreshToken, companyName, role];

  // Guards against tokens ending up in logs by accident.
  @override
  String toString() => 'AuthTokens(***)';
}
