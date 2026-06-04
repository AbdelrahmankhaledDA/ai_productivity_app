import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/hive_service.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<UserModel?> getCachedUser();
  Future<String?> getCachedAccessToken();
  Future<void> cacheSession({
    required UserModel user,
    String? accessToken,
  });
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._hiveService);

  final HiveService _hiveService;

  @override
  Future<UserModel?> getCachedUser() async {
    final raw = await _hiveService.get<Map>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.authUserSessionKey,
    );
    if (raw == null) {
      return null;
    }
    return UserModel.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<String?> getCachedAccessToken() async {
    return _hiveService.get<String>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.authAccessTokenKey,
    );
  }

  @override
  Future<void> cacheSession({
    required UserModel user,
    String? accessToken,
  }) async {
    await _hiveService.put<Map>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.authUserSessionKey,
      value: user.toJson(),
    );

    if (accessToken == null || accessToken.isEmpty) {
      await _hiveService.delete(
        boxName: AppStrings.hiveBoxName,
        key: AppStrings.authAccessTokenKey,
      );
      return;
    }

    await _hiveService.put<String>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.authAccessTokenKey,
      value: accessToken,
    );
  }

  @override
  Future<void> clearSession() async {
    await _hiveService.delete(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.authUserSessionKey,
    );
    await _hiveService.delete(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.authAccessTokenKey,
    );
  }
}
