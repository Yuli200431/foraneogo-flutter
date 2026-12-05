import 'package:dio/dio.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_user_model.dart';
import '../services/auth_remote_service.dart';
import '../../../../core/storage/secure_storage.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteService _remoteService;
  final SecureStorage _secureStorage;

  Future<AuthUser?>? _refreshInProgress;
  int _sessionGeneration = 0;

  Future<void> _tokenWriteQueue = Future<void>.value();

  AuthRepositoryImpl(this._remoteService, this._secureStorage);

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final generationAtStart = _sessionGeneration;

    final response = await _remoteService.signIn(
      email: email,
      password: password,
    );

    // Impedir que un login anterior restaure una sesión cerrada.
    if (generationAtStart != _sessionGeneration) {
      throw StateError(
        'El inicio de sesión fue cancelado porque la sesión cambió.',
      );
    }

    return _saveAuthenticatedSession(response, generationAtStart);
  }

  Future<void> _writeSessionTokens(
    String accessToken,
    String refreshToken,
  ) async {
    try {
      await _secureStorage.saveAccessToken(accessToken);
      await _secureStorage.saveRefreshToken(refreshToken);
    } catch (_) {
      await _secureStorage.clearSession();
      rethrow;
    }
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

    final accessToken = response['access_token'];
    final refreshToken = response['refresh_token'];

    // Registro aceptado sin sesión.
    if (accessToken == null && refreshToken == null) {
      return null;
    }

    // Validar la respuesta de Supabase.
    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty) {
      throw const FormatException(
        'La respuesta no contiene una sesión válida.',
      );
    }

    final userData = response['user'];

    if (userData is! Map) {
      throw const FormatException(
        'La respuesta no contiene un usuario válido.',
      );
    }

    final user = AuthUserModel.fromJson(Map<String, dynamic>.from(userData));

    // No conservar ninguna sesión local durante el registro.
    await _secureStorage.clearSession();

    return user;
  }

  @override
  Future<void> signOut() async {
    // Invalidar las operaciones de la sesión anterior.
    _sessionGeneration++;

    // Iniciar el cierre remoto mientras el token
    // anterior todavía está disponible.
    final remoteSignOut = _remoteService.signOut();

    // Reservar inmediatamente el orden de limpieza.
    // Las escrituras nuevas deberán esperar este cierre.
    final clearOperation = _tokenWriteQueue.then((_) async {
      try {
        await remoteSignOut;
      } finally {
        // Eliminar los tokens aunque falle Supabase.
        await _secureStorage.clearSession();
      }
    });

    // Mantener operativa la cola para futuras sesiones.
    _tokenWriteQueue = clearOperation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    await clearOperation;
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
    final generationAtStart = _sessionGeneration;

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
    // No restaurar una sesión cerrada mientras se renovaban los tokens.
    if (generationAtStart != _sessionGeneration) {
      return null;
    }

    try {
      final user = await _saveAuthenticatedSession(response, generationAtStart);

      // Si la sesión cambió durante el guardado,
      // descartar el resultado de la renovación.
      if (generationAtStart != _sessionGeneration) {
        return null;
      }

      return user;
    } on StateError {
      // Una renovación invalidada por el cierre
      // de sesión no debe restaurar al usuario.
      if (generationAtStart != _sessionGeneration) {
        return null;
      }

      rethrow;
    }
  }

  Future<AuthUser> _saveAuthenticatedSession(
    Map<String, dynamic> response,
    int generationAtStart,
  ) async {
    final userData = response['user'];
    final accessToken = response['access_token'];
    final refreshToken = response['refresh_token'];

    if (userData is! Map) {
      throw const FormatException(
        'La respuesta no contiene un usuario válido.',
      );
    }

    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty) {
      throw const FormatException(
        'La respuesta no contiene una sesión válida.',
      );
    }

    final user = AuthUserModel.fromJson(Map<String, dynamic>.from(userData));

    final writeOperation = _tokenWriteQueue.then((_) async {
      // Comprobar que la sesión siga siendo válida
      // justo antes de comenzar la escritura.
      if (generationAtStart != _sessionGeneration) {
        throw StateError(
          'La sesión fue invalidada antes de guardar los tokens.',
        );
      }

      await _writeSessionTokens(accessToken, refreshToken);
    });

    // Mantener la cola operativa incluso si una escritura falla.
    _tokenWriteQueue = writeOperation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    await writeOperation;

    return user;
  }
}
