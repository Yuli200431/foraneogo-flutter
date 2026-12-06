import 'package:dio/dio.dart';

class TokenRefreshInterceptor extends Interceptor {
  final Dio dio;
  final Future<bool> Function() refreshSession;
  final Future<String?> Function()? getAccessToken;
  final void Function() onSessionExpired;

  TokenRefreshInterceptor({
    required this.dio,
    required this.refreshSession,
    this.getAccessToken,
    required this.onSessionExpired,
  });

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;

    final requiresAuth = options.extra['requiresAuth'] != false;
    final alreadyRetried = options.extra['tokenRefreshRetried'] == true;
    final isUnauthorized = err.response?.statusCode == 401;

    if (!requiresAuth || alreadyRetried || !isUnauthorized) {
      handler.next(err);
      return;
    }

    try {
      // Token utilizado por la solicitud original.
      final authorization = options.headers.entries
          .where((entry) => entry.key.toLowerCase() == 'authorization')
          .map((entry) => entry.value?.toString())
          .firstOrNull;

      final requestToken = authorization?.startsWith('Bearer ') == true
          ? authorization!.substring(7)
          : null;

      // Evitar renovar una solicitud de una sesión anterior.
      if (getAccessToken != null) {
        final currentToken = await getAccessToken!();

        if (requestToken != null &&
            currentToken != null &&
            requestToken != currentToken) {
          handler.next(err);
          return;
        }
      }

      // Intentar renovar la sesión.
      final refreshed = await refreshSession();

      if (!refreshed) {
        var sessionChanged = false;

        if (getAccessToken != null) {
          final currentToken = await getAccessToken!();

          // Solo consideramos una sesión nueva cuando
          // existe un token diferente al de la solicitud.
          sessionChanged =
              currentToken != null &&
              currentToken.isNotEmpty &&
              requestToken != currentToken;
        }

        if (!sessionChanged) {
          onSessionExpired();
        }

        handler.next(err);
        return;
      }

      // Evitar reintentos infinitos.
      final retryOptions = options.copyWith(
        extra: {...options.extra, 'tokenRefreshRetried': true},
      );

      // Repetir la solicitud con el token actualizado.
      final response = await dio.request<dynamic>(
        retryOptions.path,
        data: retryOptions.data,
        queryParameters: retryOptions.queryParameters,
        options: Options(
          method: retryOptions.method,
          headers: Map<String, dynamic>.from(retryOptions.headers),
          extra: Map<String, dynamic>.from(retryOptions.extra),
          responseType: retryOptions.responseType,
        ),
      );

      handler.resolve(response);
    } catch (_) {
      handler.next(err);
    }
  }
}
