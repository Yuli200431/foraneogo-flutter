import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';

import 'package:foraneogo_flutter/core/config/app_config.dart';
import 'package:foraneogo_flutter/core/storage/secure_storage.dart';
import 'package:foraneogo_flutter/core/network/dio_client.dart';
import 'package:foraneogo_flutter/core/network/api_service.dart';

void main() {
  test('Conexion de Flutter con Supabase mediante Dio', () async {
    expect(AppConfig.apiBaseUrl, isNotEmpty);
    expect(AppConfig.supabaseKey, isNotEmpty);

    final secureStorage = SecureStorage(
      const FlutterSecureStorage(),
    );

    final dio = DioClient.create(secureStorage);
    final apiService = ApiService(dio);

    try {
      final response = await apiService.get(
        '/auth/v1/health',
        options: Options(
          extra: {'requiresAuth': false},
        ),
      );

      expect(response.statusCode, 200);
    } finally {
      dio.close();
    }
  });
}