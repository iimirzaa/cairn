import '../../domain/entities/company_profile.dart';

class CompanyProfileModel extends CompanyProfile {
  const CompanyProfileModel({
    required super.legalName, required super.addressLine1, super.addressLine2 = '',
    required super.city, super.state = '', super.postalCode = '', required super.country,
    required super.fleetSize, super.registrationNumber = '',
  });

  factory CompanyProfileModel.fromEntity(CompanyProfile entity) => CompanyProfileModel(
    legalName: entity.legalName, addressLine1: entity.addressLine1,
    addressLine2: entity.addressLine2, city: entity.city, state: entity.state,
    postalCode: entity.postalCode, country: entity.country,
    fleetSize: entity.fleetSize, registrationNumber: entity.registrationNumber,
  );
}
