import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/secure_storage.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorage _secureStorage;

  AuthInterceptor(this._secureStorage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final supabaseUri = Uri.parse(AppConfig.apiBaseUrl);

      final isSupabase =
          options.uri.origin == supabaseUri.origin &&
          options.uri.scheme == 'https';

      // Bloquear peticiones hacia servidores externos.
      if (!isSupabase) {
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.cancel,
            error: 'Destino no autorizado.',
          ),
        );
        return;
      }

      final requiresAuth = options.extra['requiresAuth'] != false;

      // Crear un mapa nuevo para evitar reutilizar
      // la estructura interna de cabeceras de Dio.
      final headers = <String, dynamic>{};

      for (final entry in options.headers.entries) {
        if (entry.key.toLowerCase() != 'authorization') {
          headers[entry.key] = entry.value;
        }
      }

      // Agregar el token vigente.
      if (requiresAuth) {
        final token = await _secureStorage.getAccessToken();

        if (token != null && token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      options.headers = headers;

      handler.next(options);
    } catch (error) {
      handler.reject(DioException(requestOptions: options, error: error));
    }
  }
}
