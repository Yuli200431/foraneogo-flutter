import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:foraneogo_flutter/core/network/api_service.dart';
import 'package:foraneogo_flutter/core/storage/secure_storage.dart';
import 'package:foraneogo_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:foraneogo_flutter/features/auth/data/services/auth_remote_service.dart';

class FakeAuthRemoteService extends AuthRemoteService {
  FakeAuthRemoteService() : super(ApiService(Dio()));

  Map<String, dynamic> registrationResponse = {};
  Map<String, dynamic> loginResponse = {};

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
    return loginResponse;
  }
}

class FakeSecureStorage extends SecureStorage {
  FakeSecureStorage() : super(const FlutterSecureStorage());

  String? accessToken;
  String? refreshToken;

  bool failOnRefreshToken = false;
  bool sessionCleared = false;

  int tokenWrites = 0;

  @override
  Future<void> saveAccessToken(String token) async {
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
}
