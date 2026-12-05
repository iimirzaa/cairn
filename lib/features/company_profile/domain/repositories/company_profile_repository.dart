import '../entities/company_profile.dart';

abstract class CompanyProfileRepository {
  Future<bool> isProfileComplete();
  Future<CompanyProfile?> getProfile();
  Future<void> createProfile(CompanyProfile profile);
}
