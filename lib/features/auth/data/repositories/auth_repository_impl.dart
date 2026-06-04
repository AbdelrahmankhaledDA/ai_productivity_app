import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import '../../../../core/network/api_client.dart';
import '../../../../core/utils/connectivity_service.dart';
import '../../../../core/utils/custom_exceptions.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remote,
    required AuthLocalDataSource local,
    required this._connectivity,
    required this._apiClient,
    required this._supabaseClient,
  }) : _local = local;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final ConnectivityService _connectivity;
  final ApiClient _apiClient;
  final SupabaseClient _supabaseClient;

  @override
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final user = await _remote.signInWithEmail(
      email: email,
      password: password,
    );
    return _persistAuthenticatedUser(user);
  }

  @override
  Future<UserEntity> signUpWithEmail({
    required String email,
    required String password,
    String? name,
  }) async {
    final user = await _remote.signUpWithEmail(
      email: email,
      password: password,
      name: name,
    );
    return _persistAuthenticatedUser(user);
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    final user = await _remote.signInWithGoogle();
    return _persistAuthenticatedUser(user);
  }

  @override
  Future<void> signOut() async {
    final isOnline = await _connectivity.isOnline;
    if (isOnline) {
      try {
        await _remote.signOut();
      } on AuthException {
        rethrow;
      } catch (_) {}
    }
    await _local.clearSession();
    _apiClient.setAuthToken(null);
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final cachedUser = await _local.getCachedUser();
    final isOnline = await _connectivity.isOnline;

    if (!isOnline) {
      return cachedUser?.toEntity();
    }

    try {
      final remoteUser = await _remote.fetchCurrentUser();
      if (remoteUser == null) {
        if (cachedUser != null) {
          return cachedUser.toEntity();
        }
        return null;
      }

      return _persistAuthenticatedUser(remoteUser);
    } on AuthException {
      rethrow;
    } catch (_) {
      return cachedUser?.toEntity();
    }
  }

  Future<UserEntity> _persistAuthenticatedUser(UserModel user) async {
    final accessToken = _supabaseClient.auth.currentSession?.accessToken;
    await _local.cacheSession(user: user, accessToken: accessToken);
    _apiClient.setAuthToken(accessToken);
    return user.toEntity();
  }
}
