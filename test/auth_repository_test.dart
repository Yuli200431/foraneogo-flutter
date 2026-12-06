import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:foraneogo_flutter/core/network/api_service.dart';
import 'package:foraneogo_flutter/core/storage/secure_storage.dart';
import 'package:foraneogo_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:foraneogo_flutter/features/auth/data/services/auth_remote_service.dart';
import 'dart:async';

class FakeAuthRemoteService extends AuthRemoteService {
  FakeAuthRemoteService() : super(ApiService(Dio()));

  Map<String, dynamic> registrationResponse = {};
  Map<String, dynamic> loginResponse = {};

  Completer<Map<String, dynamic>>? loginCompleter;

  Completer<Map<String, dynamic>>? refreshCompleter;
  int refreshCalls = 0;
  int signOutCalls = 0;

  Completer<void>? signOutCompleter;
  Completer<void>? signOutStarted;

  @override
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
  }) async {
    return registrationResponse;
  }


  @override
  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    if (loginCompleter != null) {
      return loginCompleter!.future;
    }

    return loginResponse;
  }

  @override
  Future<Map<String, dynamic>> refreshSession(
    String refreshToken,
  ) async {
    refreshCalls++;

    if (refreshCompleter != null) {
      return refreshCompleter!.future;
    }

    throw StateError('No se configuró una respuesta de renovación');
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;

    if (signOutCompleter != null) {
      signOutStarted?.complete();
      await signOutCompleter!.future;
    }
  }

}

class FakeSecureStorage extends SecureStorage {
  FakeSecureStorage() : super(const FlutterSecureStorage());

  String? accessToken;
  String? refreshToken;

  bool failOnRefreshToken = false;
  bool sessionCleared = false;

  Completer<void>? accessTokenWriteGate;
  Completer<void>? accessTokenWriteStarted;

  int tokenWrites = 0;


  @override
  Future<void> saveAccessToken(String token) async {
    if (accessTokenWriteGate != null) {
      accessTokenWriteStarted?.complete();
      await accessTokenWriteGate!.future;
    }

    tokenWrites++;
    accessToken = token;
  }


  @override
  Future<void> saveRefreshToken(String token) async {
    if (failOnRefreshToken) {
      throw Exception('Error al almacenar el refresh token');
    }

    tokenWrites++;
    refreshToken = token;
  }

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<void> clearSession() async {
    accessToken = null;
    refreshToken = null;
    sessionCleared = true;
  }
}

void main() {
  late FakeAuthRemoteService remoteService;
  late FakeSecureStorage secureStorage;
  late AuthRepositoryImpl repository;

  const userData = {'id': 'usuario-prueba', 'email': 'prueba@example.com'};

  const sessionResponse = {
    'user': userData,
    'access_token': 'access-token-prueba',
    'refresh_token': 'refresh-token-prueba',
  };

  setUp(() {
    remoteService = FakeAuthRemoteService();
    secureStorage = FakeSecureStorage();

    repository = AuthRepositoryImpl(remoteService, secureStorage);
  });

  group('Registro en AuthRepositoryImpl', () {
    test('Registro exitoso no almacena los tokens', () async {
      remoteService.registrationResponse = sessionResponse;

      final user = await repository.signUp(
        email: 'prueba@example.com',
        password: 'Prueba123',
      );

      expect(user, isNotNull);
      expect(user?.id, 'usuario-prueba');
      expect(user?.email, 'prueba@example.com');

      expect(await secureStorage.getAccessToken(), isNull);
      expect(await secureStorage.getRefreshToken(), isNull);
      expect(secureStorage.tokenWrites, 0);
    });

    test('Registro sin sesión no almacena tokens', () async {
      remoteService.registrationResponse = {'user': userData};

      final user = await repository.signUp(
        email: 'prueba@example.com',
        password: 'Prueba123',
      );

      expect(user, isNull);
      expect(await secureStorage.getAccessToken(), isNull);
      expect(await secureStorage.getRefreshToken(), isNull);
      expect(secureStorage.tokenWrites, 0);
    });

    test('Registro con tokens incompletos rechaza la sesión', () async {
      remoteService.registrationResponse = {
        'user': userData,
        'access_token': 'access-token-prueba',
      };

      await expectLater(
        repository.signUp(email: 'prueba@example.com', password: 'Prueba123'),
        throwsA(isA<FormatException>()),
      );

      expect(await secureStorage.getAccessToken(), isNull);
      expect(await secureStorage.getRefreshToken(), isNull);
    });
  });

  group('Inicio de sesión en AuthRepositoryImpl', () {
    test('Inicio de sesión almacena ambos tokens', () async {
      remoteService.loginResponse = sessionResponse;

      final user = await repository.signIn(
        email: 'prueba@example.com',
        password: 'Prueba123',
      );

      expect(user.id, 'usuario-prueba');
      expect(user.email, 'prueba@example.com');

      expect(await secureStorage.getAccessToken(), 'access-token-prueba');

      expect(await secureStorage.getRefreshToken(), 'refresh-token-prueba');

      expect(secureStorage.tokenWrites, 2);
    });

    test('Fallo de almacenamiento limpia la sesión local', () async {
      remoteService.loginResponse = sessionResponse;
      secureStorage.failOnRefreshToken = true;

      await expectLater(
        repository.signIn(email: 'prueba@example.com', password: 'Prueba123'),
        throwsA(isA<Exception>()),
      );

      expect(secureStorage.sessionCleared, isTrue);
      expect(await secureStorage.getAccessToken(), isNull);
      expect(await secureStorage.getRefreshToken(), isNull);
    });
  });

  test('Una renovacion pendiente no debe restaurar la sesion cerrada', () async {
    // Simular una sesión que ya estaba iniciada.
    secureStorage.accessToken = 'access-token-anterior';
    secureStorage.refreshToken = 'refresh-token-anterior';

    // Mantener pendiente la respuesta de renovación.
    remoteService.refreshCompleter = Completer<Map<String, dynamic>>();

    final pendingRefresh = repository.refreshSession();

    // Permitir que comience la solicitud de renovación.
    await Future<void>.delayed(Duration.zero);

    expect(remoteService.refreshCalls, 1);

    // Cerrar sesión antes de recibir los nuevos tokens.
    await repository.signOut();

    expect(remoteService.signOutCalls, 1);
    expect(await secureStorage.getAccessToken(), isNull);
    expect(await secureStorage.getRefreshToken(), isNull);

    // Simular una respuesta tardía de Supabase.
    remoteService.refreshCompleter!.complete({
      'user': {
        'id': 'usuario-prueba',
        'email': 'prueba@example.com',
      },
      'access_token': 'access-token-nuevo',
      'refresh_token': 'refresh-token-nuevo',
    });

    await pendingRefresh;

    // La sesión debe permanecer cerrada.
    expect(await secureStorage.getAccessToken(), isNull);
    expect(await secureStorage.getRefreshToken(), isNull);
  });

  test('El cierre de sesion invalida una escritura de tokens pendiente', () async {
    secureStorage.accessToken = 'access-token-anterior';
    secureStorage.refreshToken = 'refresh-token-anterior';

    remoteService.refreshCompleter = Completer<Map<String, dynamic>>();

    secureStorage.accessTokenWriteGate = Completer<void>();
    secureStorage.accessTokenWriteStarted = Completer<void>();

    final pendingRefresh = repository.refreshSession();

    await Future<void>.delayed(Duration.zero);

    expect(remoteService.refreshCalls, 1);

    remoteService.refreshCompleter!.complete({
      'user': {
        'id': 'usuario-prueba',
        'email': 'prueba@example.com',
      },
      'access_token': 'access-token-nuevo',
      'refresh_token': 'refresh-token-nuevo',
    });

    // Esperar hasta que la renovación intente guardar el access token.
    await secureStorage.accessTokenWriteStarted!.future;

    // Cerrar sesión mientras la escritura está detenida.

    final pendingSignOut = repository.signOut();

    // Permitir que termine la escritura pendiente.
    secureStorage.accessTokenWriteGate!.complete();

    // Esperar a que finalicen ambas operaciones.
    await Future.wait([
      pendingRefresh,
      pendingSignOut,
    ]);

    // Ningún token debería reaparecer después del cierre.
    expect(await secureStorage.getAccessToken(), isNull);
    expect(await secureStorage.getRefreshToken(), isNull);
  });

  test('Un inicio de sesion pendiente no restaura una sesion cerrada', () async {
    remoteService.loginCompleter = Completer<Map<String, dynamic>>();

    // Iniciar el login, pero mantener pendiente la respuesta.
    final pendingLogin = repository.signIn(
      email: 'prueba@example.com',
      password: 'Prueba123',
    );

    // Cerrar sesión antes de recibir la respuesta del login.
    await repository.signOut();

    expect(await secureStorage.getAccessToken(), isNull);
    expect(await secureStorage.getRefreshToken(), isNull);

    // Simular que el login anterior termina después del cierre.
    remoteService.loginCompleter!.complete({
      'user': {
        'id': 'usuario-prueba',
        'email': 'prueba@example.com',
      },
      'access_token': 'access-token-nuevo',
      'refresh_token': 'refresh-token-nuevo',
    });

    await expectLater(
      pendingLogin,
      throwsA(isA<StateError>()),
    );
    // La respuesta anterior no debe restaurar los tokens.
    expect(await secureStorage.getAccessToken(), isNull);
    expect(await secureStorage.getRefreshToken(), isNull);
  });

  test('Un cierre anterior no elimina una sesion nueva', () async {
    // Simular una sesión existente.
    secureStorage.accessToken = 'access-token-anterior';
    secureStorage.refreshToken = 'refresh-token-anterior';

    // Mantener pendiente la respuesta del cierre remoto.
    remoteService.signOutCompleter = Completer<void>();
    remoteService.signOutStarted = Completer<void>();

    final pendingSignOut = repository.signOut();

    await remoteService.signOutStarted!.future;

    // Simular que comienza un inicio de sesión nuevo.
    remoteService.loginResponse = {
      'user': {
        'id': 'usuario-nuevo',
        'email': 'nuevo@example.com',
      },
      'access_token': 'access-token-nuevo',
      'refresh_token': 'refresh-token-nuevo',
    };

    final pendingLogin = repository.signIn(
      email: 'nuevo@example.com',
      password: 'Prueba123',
    );

    // Permitir que termine el cierre anterior.
    remoteService.signOutCompleter!.complete();

    await pendingSignOut;
    await pendingLogin;

    // La nueva sesión debería permanecer almacenada.
    expect(
      await secureStorage.getAccessToken(),
      'access-token-nuevo',
    );
    expect(
      await secureStorage.getRefreshToken(),
      'refresh-token-nuevo',
    );
  });

}
