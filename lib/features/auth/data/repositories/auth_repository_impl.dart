import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_user_model.dart';
import '../services/auth_remote_service.dart';
import '../../../../core/storage/secure_storage.dart';

import 'package:dio/dio.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteService _remoteService;
  final SecureStorage _secureStorage;

  Future<AuthUser?>? _refreshInProgress;

  AuthRepositoryImpl(this._remoteService, this._secureStorage);

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _remoteService.signIn(
      email: email,
      password: password,
    );

    final user = AuthUserModel.fromJson(
      Map<String, dynamic>.from(response['user'] as Map),
    );

    final accessToken = response['access_token'] as String;
    final refreshToken = response['refresh_token'] as String;

    try {
      await _secureStorage.saveAccessToken(accessToken);
      await _secureStorage.saveRefreshToken(refreshToken);
    } catch (_) {
      await _secureStorage.clearSession();
      rethrow;
    }

    return user;
  }

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _remoteService.signUp(
      email: email,
      password: password,
    );

    final userData = response['user'];
    if (userData == null) return null;

    return AuthUserModel.fromJson(Map<String, dynamic>.from(userData as Map));
  }

  @override
  Future<void> signOut() async {
    try {
      await _remoteService.signOut();
    } finally {
      await _secureStorage.clearSession();
    }
  }

  @override
  Future<AuthUser?> restoreSession() async {
    return refreshSession();
  }

  @override
  Future<AuthUser?> refreshSession() {
    final inProgress = _refreshInProgress;

    if (inProgress != null) {
      return inProgress;
    }

    final future = _performRefresh();
    _refreshInProgress = future;

    future.then(
      (_) => _refreshInProgress = null,
      onError: (Object error, StackTrace stackTrace) {
        _refreshInProgress = null;
      },
    );

    return future;
  }

  Future<AuthUser?> _performRefresh() async {
    final refreshToken = await _secureStorage.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      return null;
    }

    Map<String, dynamic> response;

    try {
      response = await _remoteService.refreshSession(refreshToken);
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;

      final responseData = error.response?.data;

      final errorCode = responseData is Map
          ? (responseData['error_code'] ?? responseData['code'])
          : null;

      const invalidSessionCodes = {
        'refresh_token_not_found',
        'refresh_token_already_used',
        'session_not_found',
        'session_expired',
      };

      if ((statusCode == 400 || statusCode == 401) &&
          invalidSessionCodes.contains(errorCode)) {
        await _secureStorage.clearSession();
        return null;
      }
      rethrow;
    }

    final userData = response['user'];

    if (userData is! Map) {
      throw const FormatException(
        'La respuesta de renovación no contiene un usuario válido.',
      );
    }

    final user = AuthUserModel.fromJson(Map<String, dynamic>.from(userData));

    final accessToken = response['access_token'] as String;
    final newRefreshToken = response['refresh_token'] as String;

    try {
      await _secureStorage.saveAccessToken(accessToken);
      await _secureStorage.saveRefreshToken(newRefreshToken);
    } catch (_) {
      await _secureStorage.clearSession();
      rethrow;
    }

    return user;
  }
}
