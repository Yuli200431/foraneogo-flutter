
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foraneogo_flutter/core/network/api_error_handler.dart';

void main() {
  test('Muestra un mensaje claro cuando el correo ya existe', () {
    final requestOptions = RequestOptions(path: '/auth/v1/signup');

    final error = DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: requestOptions,
        statusCode: 422,
        data: {
          'code': 'user_already_exists',
          'message': 'User already registered',
        },
      ),
    );

    expect(
      ApiErrorHandler.getMessage(error),
      'Este correo electrónico ya está registrado. '
      'Inicia sesión o utiliza otro correo.',
    );
  });

  test('Mantiene el mensaje generico para otros errores 422', () {
    final requestOptions = RequestOptions(path: '/auth/v1/signup');

    final error = DioException(
      requestOptions: requestOptions,
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: requestOptions,
        statusCode: 422,
        data: {
          'code': 'validation_failed',
          'message': 'Invalid data',
        },
      ),
    );

    expect(
      ApiErrorHandler.getMessage(error),
      'Los datos ingresados no son válidos.',
    );
  });
}
