import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:foraneogo_flutter/core/network/dio_client.dart';
import 'package:foraneogo_flutter/core/storage/secure_storage.dart';
import 'package:foraneogo_flutter/core/config/app_config.dart';

void main() {
  late Dio dio;

  setUp(() {
    final secureStorage = SecureStorage(
      const FlutterSecureStorage(),
    );

    dio = DioClient.create(secureStorage);
  });

  tearDown(() {
    dio.close();
  });

  test('Bloquea peticiones hacia servidores externos', () async {
    await expectLater(
      dio.get('https://example.com'),
      throwsA(
        isA<DioException>()
            .having(
              (error) => error.type,
              'tipo de error',
              DioExceptionType.cancel,
            )
            .having(
              (error) => error.error,
              'mensaje',
              'Destino no autorizado.',
            ),
      ),
    );
  });

  test('Las redirecciones automaticas estan desactivadas', () {
    expect(dio.options.followRedirects, isFalse);
  });

  test('La configuracion de Supabase utiliza HTTPS', () {
    final uri = Uri.parse(AppConfig.apiBaseUrl);

    expect(uri.scheme, 'https');
    expect(uri.host, isNotEmpty);
  });
}