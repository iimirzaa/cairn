import '../../domain/entities/company_profile.dart';
import '../../domain/repositories/company_profile_repository.dart';
import '../datasources/company_profile_remote_data_source.dart';
import '../models/company_profile_model.dart';

class CompanyProfileRepositoryImpl implements CompanyProfileRepository {
  const CompanyProfileRepositoryImpl(this._remote);
  final CompanyProfileRemoteDataSource _remote;

  @override
  Future<bool> isProfileComplete() => _remote.isProfileComplete();

  @override
  Future<CompanyProfile?> getProfile() async {
    final map = await _remote.getProfile();
    return map.isEmpty ? null : CompanyProfile.fromMap(map);
  }

  @override
  Future<void> createProfile(CompanyProfile profile) =>
      _remote.createProfile(CompanyProfileModel.fromEntity(profile));
}
