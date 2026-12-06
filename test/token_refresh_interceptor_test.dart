import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:foraneogo_flutter/core/network/token_refresh_interceptor.dart';

import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';

class FakeHttpAdapter implements HttpClientAdapter {
  int requestCalls = 0;
  final List<String?> authorizationHeaders = [];
  bool alwaysUnauthorized = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCalls++;
    authorizationHeaders.add(options.headers['Authorization']?.toString());

    if (alwaysUnauthorized || requestCalls == 1) {
      return ResponseBody.fromString(
        '{"error":"token_expired"}',
        401,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }

    return ResponseBody.fromString(
      jsonEncode({'resultado': 'correcto'}),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('No renueva el token en solicitudes publicas', () async {
    var refreshCalls = 0;

    final dio = Dio(BaseOptions(baseUrl: 'https://ejemplo.supabase.co'));

    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshSession: () async {
          refreshCalls++;
          return true;
        },
        onSessionExpired: () {},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: 401),
              type: DioExceptionType.badResponse,
            ),
          );
        },
      ),
    );

    try {
      await dio.get(
        '/auth/v1/token',
        options: Options(extra: {'requiresAuth': false}),
      );
    } on DioException catch (error) {
      expect(error.response?.statusCode, 401);
    } finally {
      dio.close();
    }

    expect(refreshCalls, 0);
  });

  test('Renueva el token y reintenta una solicitud protegida', () async {
    var refreshCalls = 0;

    final dio = Dio(BaseOptions(baseUrl: 'https://ejemplo.supabase.co'));

    final adapter = FakeHttpAdapter();
    dio.httpClientAdapter = adapter;

    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshSession: () async {
          refreshCalls++;
          return true;
        },
        onSessionExpired: () {},
      ),
    );

    try {
      final response = await dio.get('/rest/v1/alojamientos');

      expect(response.statusCode, 200);
      expect(response.data['resultado'], 'correcto');
      expect(refreshCalls, 1);
      expect(adapter.requestCalls, 2);
    } finally {
      dio.close();
    }
  });

  test('Notifica sesion expirada si la renovacion falla', () async {
    var refreshCalls = 0;
    var sessionExpiredCalls = 0;

    final dio = Dio(BaseOptions(baseUrl: 'https://ejemplo.supabase.co'));

    final adapter = FakeHttpAdapter();
    dio.httpClientAdapter = adapter;

    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshSession: () async {
          refreshCalls++;
          return false;
        },
        onSessionExpired: () {
          sessionExpiredCalls++;
        },
      ),
    );

    try {
      await expectLater(
        dio.get('/rest/v1/alojamientos'),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'codigo HTTP',
            401,
          ),
        ),
      );

      expect(refreshCalls, 1);
      expect(sessionExpiredCalls, 1);
      expect(adapter.requestCalls, 1);
    } finally {
      dio.close();
    }
  });

  test('No entra en un ciclo infinito si el reintento devuelve 401', () async {
    var refreshCalls = 0;
    var sessionExpiredCalls = 0;

    final dio = Dio(BaseOptions(baseUrl: 'https://ejemplo.supabase.co'));

    final adapter = FakeHttpAdapter();
    adapter.alwaysUnauthorized = true;
    dio.httpClientAdapter = adapter;

    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshSession: () async {
          refreshCalls++;
          return true;
        },
        onSessionExpired: () {
          sessionExpiredCalls++;
        },
      ),
    );

    try {
      await expectLater(
        dio.get('/rest/v1/alojamientos'),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'codigo HTTP',
            401,
          ),
        ),
      );

      expect(refreshCalls, 1);
      expect(adapter.requestCalls, 2);
      expect(sessionExpiredCalls, 0);
    } finally {
      dio.close();
    }
  });

  test('No renueva una solicitud con un token anterior', () async {
    var refreshCalls = 0;
    var sessionExpiredCalls = 0;

    final dio = Dio(BaseOptions(baseUrl: 'https://ejemplo.supabase.co'));

    final adapter = FakeHttpAdapter();
    dio.httpClientAdapter = adapter;

    // Simular que la solicitud antigua utilizó este token.
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Authorization'] = 'Bearer token-anterior';
          handler.next(options);
        },
      ),
    );

    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshSession: () async {
          refreshCalls++;
          return true;
        },
        getAccessToken: () async => 'token-nuevo',
        onSessionExpired: () {
          sessionExpiredCalls++;
        },
      ),
    );

    try {
      await expectLater(
        dio.get('/rest/v1/alojamientos'),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'codigo HTTP',
            401,
          ),
        ),
      );

      expect(refreshCalls, 0);
      expect(sessionExpiredCalls, 0);
      expect(adapter.requestCalls, 1);
    } finally {
      dio.close();
    }
  });

  test('Una renovacion antigua no cierra una sesion nueva', () async {
    var refreshCalls = 0;
    var sessionExpiredCalls = 0;

    var currentToken = 'token-anterior';

    final refreshStarted = Completer<void>();
    final refreshResult = Completer<bool>();

    final dio = Dio(BaseOptions(baseUrl: 'https://ejemplo.supabase.co'));

    final adapter = FakeHttpAdapter();
    dio.httpClientAdapter = adapter;

    // Simular una solicitud enviada con el token anterior.
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Authorization'] = 'Bearer token-anterior';
          handler.next(options);
        },
      ),
    );

    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshSession: () {
          refreshCalls++;
          refreshStarted.complete();
          return refreshResult.future;
        },
        getAccessToken: () async => currentToken,
        onSessionExpired: () {
          sessionExpiredCalls++;
        },
      ),
    );

    try {
      final pendingRequest = dio.get('/rest/v1/alojamientos');

      // Esperar a que comience la renovación.
      await refreshStarted.future;

      // Simular que el usuario inició una sesión nueva.
      currentToken = 'token-nuevo';

      // La renovación de la sesión anterior falla.
      refreshResult.complete(false);

      await expectLater(
        pendingRequest,
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'codigo HTTP',
            401,
          ),
        ),
      );

      expect(refreshCalls, 1);
      expect(sessionExpiredCalls, 0);
      expect(adapter.requestCalls, 1);
    } finally {
      dio.close();
    }
  });

  test('Notifica expiracion cuando se eliminan los tokens', () async {
    var sessionExpiredCalls = 0;
    String? currentToken = 'token-anterior';

    final dio = Dio(BaseOptions(baseUrl: 'https://ejemplo.supabase.co'));

    final adapter = FakeHttpAdapter();
    dio.httpClientAdapter = adapter;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Authorization'] = 'Bearer token-anterior';
          handler.next(options);
        },
      ),
    );

    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshSession: () async {
          // Simular que el repositorio invalida la sesión.
          currentToken = null;
          return false;
        },
        getAccessToken: () async => currentToken,
        onSessionExpired: () {
          sessionExpiredCalls++;
        },
      ),
    );

    try {
      await expectLater(
        dio.get('/rest/v1/alojamientos'),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'codigo HTTP',
            401,
          ),
        ),
      );

      expect(sessionExpiredCalls, 1);
      expect(adapter.requestCalls, 1);
    } finally {
      dio.close();
    }
  });

  test('El reintento utiliza el access token renovado', () async {
    var refreshCalls = 0;
    var currentToken = 'token-anterior';

    final dio = Dio(BaseOptions(baseUrl: 'https://ejemplo.supabase.co'));

    final adapter = FakeHttpAdapter();
    dio.httpClientAdapter = adapter;

    // Simular el comportamiento de AuthInterceptor.
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Authorization'] = 'Bearer $currentToken';
          handler.next(options);
        },
      ),
    );

    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshSession: () async {
          refreshCalls++;
          currentToken = 'token-nuevo';
          return true;
        },
        getAccessToken: () async => currentToken,
        onSessionExpired: () {},
      ),
    );

    try {
      final response = await dio.get('/rest/v1/alojamientos');

      expect(response.statusCode, 200);
      expect(refreshCalls, 1);
      expect(adapter.requestCalls, 2);

      expect(adapter.authorizationHeaders, [
        'Bearer token-anterior',
        'Bearer token-nuevo',
      ]);
    } finally {
      dio.close();
    }
  });
}
