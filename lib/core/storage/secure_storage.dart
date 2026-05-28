/* utilizamos patron singleton para interactuar varias veces 
con esto dentro del proyecto, solo extiste un sola instancia dentro de la app*/

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  /* constructor */
  static final SecureStorage _instance = SecureStorage._internal();
  factory SecureStorage() => _instance;
  SecureStorage._internal();

  final _storage = const FlutterSecureStorage();

  static const _tokenKey = 'jwt_token';
  static const _userKey = 'user_data';

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<void> saveUser(String userJson) =>
      _storage.write(key: _userKey, value: userJson);

  Future<String?> getUser() => _storage.read(key: _userKey);

  Future<void> clear() => _storage.deleteAll();
}
