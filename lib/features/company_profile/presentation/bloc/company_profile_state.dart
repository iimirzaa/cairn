import 'package:equatable/equatable.dart';
import '../../domain/entities/company_profile.dart';

enum CompanyProfileStatus { initial, loading, needsSetup, submitting, complete, failure }

class CompanyProfileState extends Equatable {
  const CompanyProfileState(
    this.status, {
    this.message,
    this.profile,
    this.fieldErrors = const {},
  });

  final CompanyProfileStatus status;
  final String? message;
  final CompanyProfile? profile;
  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [status, message, profile, fieldErrors];
}
