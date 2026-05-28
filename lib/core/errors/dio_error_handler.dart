import 'package:dio/dio.dart';

String handleDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'Tiempo de espera agotado. Verifica tu conexión.';
    case DioExceptionType.connectionError:
      return 'Sin conexión al servidor. Verifica tu red.';
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode;
      if (code == 401) return 'Sesión expirada. Inicia sesión de nuevo.';
      if (code == 403) return 'No tienes permiso para realizar esta acción.';
      if (code == 404) return 'Recurso no encontrado.';
      if (code != null && code >= 500)
        return 'Error en el servidor. Intenta de nuevo.';
      return e.response?.data?['error'] ?? 'Error inesperado.';
    case DioExceptionType.cancel:
      return 'La solicitud fue cancelada.';
    default:
      return 'Error de conexión. Intenta de nuevo.';
  }
}
