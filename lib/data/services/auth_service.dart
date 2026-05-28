import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../../core/network/api_client.dart';

// Responsabilidad: hacer las llamadas HTTP de autenticación
class AuthService {
  final ApiClient _apiClient;
  AuthService(this._apiClient);

  // POST /api/v1/auth/login/student
  Future<Map<String, dynamic>> loginStudent(
    String email,
    String password,
  ) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/login/student',
        data: {'email': email, 'password': password},
      );
      return response.data['data'];
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Error de conexión';
      throw Exception(msg);
    }
  }

  // POST /api/v1/auth/login/admin
  Future<Map<String, dynamic>> loginAdmin(String email, String password) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/login/admin',
        data: {'email': email, 'password': password},
      );
      return response.data['data'];
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Error de conexión';
      throw Exception(msg);
    }
  }

  // POST /api/v1/auth/logout
  Future<void> logout() async {
    try {
      await _apiClient.dio.post('/auth/logout');
    } catch (_) {}
  }

  // GET /api/v1/auth/me
  Future<UserModel> getMe() async {
    final response = await _apiClient.dio.get('/auth/me');
    return UserModel.fromJson(response.data['data']);
  }
}
