import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/secure_storage.dart';
import 'auth_interceptor.dart';

class DioClient {
  DioClient._();

  static Dio create(SecureStorage secureStorage) {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        sendTimeout: AppConfig.sendTimeout,

        // Evitar redirecciones automáticas.
        followRedirects: false,

        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'apikey': AppConfig.supabaseKey,
        },
      ),
    );

    dio.interceptors.add(
      AuthInterceptor(secureStorage),
    );

    return dio;
  }
}