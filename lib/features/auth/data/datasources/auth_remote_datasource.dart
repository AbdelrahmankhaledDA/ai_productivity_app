import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import '../../../../core/utils/custom_exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  });

  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    String? name,
  });

  Future<UserModel> signInWithGoogle();

  Future<UserModel?> fetchCurrentUser();

  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return _resolveUserModel(response.user, 'Sign in failed');
    } catch (error) {
      throw _mapAuthFailure(error, fallbackMessage: 'Sign in failed');
    }
  }

  @override
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: _buildMetadata(name: name),
      );

      if (response.session == null && response.user != null) {
        throw const AuthException(
          message:
              'Please check your email and click the confirmation link to activate your account.',
          code: 'email_confirmation_required',
        );
      }

      return _resolveUserModel(response.user, 'Sign up failed');
    } catch (error) {
      if (error is AuthException) rethrow;
      throw _mapAuthFailure(error, fallbackMessage: 'Sign up failed');
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      await _client.auth.signInWithOAuth(OAuthProvider.google);
      final user = _client.auth.currentUser;
      if (user == null) {
        throw const AuthException(
          message: 'Google sign in did not return an active session',
          code: 'google_sign_in_incomplete',
        );
      }
      return UserModel.fromSupabaseUser(user);
    } catch (error) {
      if (error is AuthException) rethrow;
      throw _mapAuthFailure(error, fallbackMessage: 'Google sign in failed');
    }
  }

  @override
  Future<UserModel?> fetchCurrentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return UserModel.fromSupabaseUser(user);
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (error) {
      if (error is AuthException) rethrow;
      throw _mapAuthFailure(error, fallbackMessage: 'Sign out failed');
    }
  }

  UserModel _resolveUserModel(User? user, String fallbackMessage) {
    if (user == null) {
      throw AuthException(message: fallbackMessage, code: 'missing_user');
    }
    return UserModel.fromSupabaseUser(user);
  }

  Map<String, dynamic>? _buildMetadata({String? name}) {
    final normalizedName = name?.trim();
    if (normalizedName == null || normalizedName.isEmpty) return null;
    return {'full_name': normalizedName, 'name': normalizedName};
  }

  AuthException _mapAuthFailure(
    Object error, {
    required String fallbackMessage,
  }) {
    if (error is AuthException) return error;

    String message = fallbackMessage;
    String? code;

    try {
      final dynamic e = error;
      final dynamic msg = e.message;
      if (msg is String && msg.isNotEmpty) message = msg;
    } catch (_) {}

    try {
      final dynamic e = error;
      final dynamic c = e.code;
      if (c is String) code = c;
    } catch (_) {}

    if (message.toLowerCase().contains('invalid login credentials') ||
        message.toLowerCase().contains('invalid credentials')) {
      message = 'Incorrect email or password. Please try again.';
      code = 'invalid_credentials';
    } else if (message.toLowerCase().contains('email not confirmed')) {
      message = 'Please confirm your email address before signing in.';
      code = 'email_not_confirmed';
    } else if (message.toLowerCase().contains('user already registered')) {
      message = 'An account with this email already exists.';
      code = 'user_already_exists';
    } else if (message.toLowerCase().contains('network') ||
        message.toLowerCase().contains('socket') ||
        message.toLowerCase().contains('connection')) {
      message = 'Network error. Please check your internet connection.';
      code = 'network_error';
    }

    return AuthException(message: message, code: code, cause: error);
  }
}
