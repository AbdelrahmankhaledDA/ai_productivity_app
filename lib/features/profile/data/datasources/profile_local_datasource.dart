import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/hive_service.dart';
import '../models/user_profile_model.dart';

abstract class ProfileLocalDataSource {
  Future<UserProfileModel?> getProfile();
  Future<void> saveProfile(UserProfileModel profile);
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  const ProfileLocalDataSourceImpl(this._hiveService);

  final HiveService _hiveService;

  static const String _profileKey = 'user_profile';

  @override
  Future<UserProfileModel?> getProfile() async {
    final raw = await _hiveService.get<Map>(
      boxName: AppStrings.hiveBoxName,
      key: _profileKey,
    );
    if (raw == null) return null;
    return UserProfileModel.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> saveProfile(UserProfileModel profile) async {
    await _hiveService.put<Map>(
      boxName: AppStrings.hiveBoxName,
      key: _profileKey,
      value: profile.toJson(),
    );
  }
}
