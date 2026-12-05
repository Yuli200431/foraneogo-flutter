import 'package:dio/dio.dart';

class ApiErrorHandler {
  ApiErrorHandler._();

  static String getMessage(Object error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'El tiempo de espera se ha agotado. Inténtalo nuevamente.';

        case DioExceptionType.transformTimeout:
          return 'Se agotó el tiempo para procesar los datos. Inténtalo nuevamente.';

        case DioExceptionType.connectionError:
          return 'No se pudo establecer la conexión. Verifica tu acceso a Internet.';

        case DioExceptionType.badCertificate:
          return 'No se pudo establecer una conexión segura.';

        case DioExceptionType.badResponse:
          return _handleStatusCode(
            error.response?.statusCode,
            error.response?.data,
          );

        case DioExceptionType.cancel:
          return 'La solicitud fue cancelada.';

        case DioExceptionType.unknown:
          return 'Ocurrió un error de comunicación. Inténtalo nuevamente.';
      }
    }

    return 'Ocurrió un error inesperado. Inténtalo nuevamente.';
  }

  static String _handleStatusCode(int? statusCode, dynamic data) {
    switch (statusCode) {
      case 400:
        return 'No se pudo procesar la solicitud. Verifica los datos ingresados.';

      case 401:
        return 'No se pudo autenticar la solicitud. Verifica tus credenciales o tu sesión.';

      case 403:
        return 'No tienes permisos para realizar esta operación.';

      case 404:
        return 'No se encontró el recurso solicitado.';

      case 409:
        return 'La operación genera un conflicto con un registro existente.';

      case 422:
        if (data is Map && data['code'] == 'user_already_exists') {
          return 'Este correo electrónico ya está registrado. '
              'Inicia sesión o utiliza otro correo.';
        }

        return 'Los datos ingresados no son válidos.';

      case 429:
        return 'Demasiadas solicitudes. Espera un momento e inténtalo nuevamente.';

      default:
        if (statusCode != null && statusCode >= 500) {
          return 'El servidor presenta inconvenientes. Inténtalo más tarde.';
        }

        return 'No se pudo completar la operación. Inténtalo nuevamente.';
    }
  }
}
