
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_user_model.dart';
import '../services/auth_remote_service.dart';
import '../../../../core/storage/secure_storage.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteService _remoteService;
  final SecureStorage _secureStorage;

  AuthRepositoryImpl(
    this._remoteService,
    this._secureStorage,
  );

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

    await _secureStorage.saveAccessToken(accessToken);
    await _secureStorage.saveRefreshToken(refreshToken);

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

    return AuthUserModel.fromJson(
      Map<String, dynamic>.from(userData as Map),
    );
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
  Future<AuthUser?> refreshSession() async {
    final refreshToken = await _secureStorage.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      return null;
    }

    final response = await _remoteService.refreshSession(refreshToken);

    final accessToken = response['access_token'] as String;
    final newRefreshToken = response['refresh_token'] as String;

    await _secureStorage.saveAccessToken(accessToken);
    await _secureStorage.saveRefreshToken(newRefreshToken);

    final userData = response['user'];
    if (userData == null) return null;

    return AuthUserModel.fromJson(
      Map<String, dynamic>.from(userData as Map),
    );
  }
}
