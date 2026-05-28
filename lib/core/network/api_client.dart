import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../storage/secure_storage.dart';

// SINGLETON — un solo cliente HTTP en toda la app
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal() {
    _setupDio();
  }

  late final Dio dio;
  final _storage = SecureStorage();

  void _setupDio() {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.urlApi,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // INTERCEPTOR: agrega el token JWT a cada petición automáticamente
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          // 401 = token expirado o inválido
          if (error.response?.statusCode == 401) {
            _storage.clear(); // limpiar sesión
          }
          return handler.next(error);
        },
      ),
    );
  }
}
