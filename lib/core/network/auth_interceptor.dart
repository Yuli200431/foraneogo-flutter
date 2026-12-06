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

      final requiresAuth =
          options.extra['requiresAuth'] != false;

      // Eliminar cualquier cabecera de autorización previa.
      options.headers.removeWhere(
        (key, _) => key.toLowerCase() == 'authorization',
      );

      // Agregar el JWT únicamente cuando sea necesario.
      if (requiresAuth) {
        final token = await _secureStorage.getAccessToken();

        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      }

      handler.next(options);
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
        ),
      );
    }
  }
}