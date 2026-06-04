import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/hive_service.dart';
import '../../../../core/utils/injection.dart';
import '../../data/datasources/profile_local_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

part 'profile_providers.g.dart';

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) {
  return ProfileRepositoryImpl(ProfileLocalDataSourceImpl(sl<HiveService>()));
}

@Riverpod(keepAlive: true)
class ProfileNotifier extends _$ProfileNotifier {
  ProfileRepository get _repository => ref.read(profileRepositoryProvider);

  @override
  Future<UserProfile?> build() async {
    return _repository.getProfile();
  }

  Future<void> updateDisplayName(String name) async {
    final current = state.asData?.value;
    if (current == null) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final updated = UserProfile(
        userId: current.userId,
        displayName: name.trim(),
        avatarUrl: current.avatarUrl,
        locale: current.locale,
        themeMode: current.themeMode,
      );
      return _repository.updateProfile(updated);
    });
  }

  Future<void> initFromAuth({
    required String userId,
    required String fallbackName,
  }) async {
    final existing = await _repository.getProfile();
    if (existing != null) return;
    final profile = UserProfile(
      userId: userId,
      displayName: fallbackName,
      locale: 'en',
      themeMode: 'system',
    );
    await _repository.updateProfile(profile);
    state = AsyncData(profile);
  }
}
