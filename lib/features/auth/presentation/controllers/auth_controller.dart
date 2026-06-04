import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/database/hive_service.dart';
import '../../../../core/utils/injection.dart';
import '../../domain/entities/user_entity.dart';
import '../providers/auth_providers.dart';

part 'auth_controller.g.dart';

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<UserEntity?> build() async {
    return null;
  }

  Future<void> checkAuthStatus() async {
    debugPrint("AUTH START");
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).getCurrentUser(),
    );
    debugPrint("AUTH END => $state");
  }

  Future<void> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref
          .read(authRepositoryProvider)
          .signInWithEmail(email: email, password: password);
      await _persistRememberMe(rememberMe: rememberMe, email: email);
      return user;
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref
          .read(authRepositoryProvider)
          .signUpWithEmail(email: email, password: password, name: name);
    });
  }

  Future<void> loginWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signInWithGoogle(),
    );
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).signOut();
      await _clearRememberMe();
      return null;
    });
  }

  Future<RememberMeState> loadRememberMe() async {
    final hive = sl<HiveService>();
    final remember = await hive.get<bool>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.rememberMeKey,
    );
    final email = await hive.get<String>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.rememberedEmailKey,
    );
    return RememberMeState(isEnabled: remember ?? false, email: email);
  }

  Future<void> _persistRememberMe({
    required bool rememberMe,
    required String email,
  }) async {
    final hive = sl<HiveService>();
    await hive.put<bool>(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.rememberMeKey,
      value: rememberMe,
    );
    if (rememberMe) {
      await hive.put<String>(
        boxName: AppStrings.hiveBoxName,
        key: AppStrings.rememberedEmailKey,
        value: email.trim(),
      );
      return;
    }
    await hive.delete(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.rememberedEmailKey,
    );
  }

  Future<void> _clearRememberMe() async {
    final hive = sl<HiveService>();
    await hive.delete(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.rememberMeKey,
    );
    await hive.delete(
      boxName: AppStrings.hiveBoxName,
      key: AppStrings.rememberedEmailKey,
    );
  }
}

class RememberMeState {
  const RememberMeState({required this.isEnabled, this.email});

  final bool isEnabled;
  final String? email;
}
