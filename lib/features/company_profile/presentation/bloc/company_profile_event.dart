import 'package:equatable/equatable.dart';
import '../../domain/entities/company_profile.dart';

abstract class CompanyProfileEvent extends Equatable {
  const CompanyProfileEvent();
  @override
  List<Object?> get props => [];
}

class CompanyProfileCheckRequested extends CompanyProfileEvent {
  const CompanyProfileCheckRequested();
}

class CompanyProfileDetailsRequested extends CompanyProfileEvent {
  const CompanyProfileDetailsRequested();
}

class CompanyProfileSubmitted extends CompanyProfileEvent {
  const CompanyProfileSubmitted(this.profile);
  final CompanyProfile profile;
  @override
  List<Object?> get props => [profile];
}
