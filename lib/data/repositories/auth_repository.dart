import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../../core/storage/secure_storage.dart';

// Intermediario entre el BLoC y el servicio HTTP
// Responsabilidad: coordinar login, guardar token y usuario
class AuthRepository {
  final AuthService _authService;
  final SecureStorage _storage;

  AuthRepository(this._authService, this._storage);

  Future<UserModel> login(String email, String password) async {
    try {
      Map<String, dynamic> data;

      // Intenta primero como estudiante, si falla intenta como admin/docente
      try {
        data = await _authService.loginStudent(email, password);
      } catch (_) {
        data = await _authService.loginAdmin(email, password);
      }

      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user']);

      // Guarda el token y el usuario en almacenamiento seguro
      await _storage.saveToken(token);
      await _storage.saveUser(user.toJsonString());

      return user;
    } catch (e) {
      throw Exception('Credenciales incorrectas');
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    await _storage.clear();
  }

  // Recupera el usuario guardado localmente (para restaurar sesión)
  Future<UserModel?> getSavedUser() async {
    final userStr = await _storage.getUser();
    if (userStr == null) return null;
    return UserModel.fromJsonString(userStr);
  }

  Future<bool> hasSession() async {
    final token = await _storage.getToken();
    return token != null;
  }
}
