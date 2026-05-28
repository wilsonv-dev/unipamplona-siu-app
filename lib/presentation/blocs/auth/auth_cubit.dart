import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../data/models/user_model.dart';
import '../../../../data/repositories/auth_repository.dart';

// ── ESTADOS ──────────────────────────────────────────────────
// Cada estado representa qué debe mostrar la UI
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

// Cargando — mostrar spinner
class AuthLoading extends AuthState {}

// Login exitoso — contiene el usuario
class AuthAuthenticated extends AuthState {
  final UserModel user;
  const AuthAuthenticated(this.user);
  @override
  List<Object?> get props => [user];
}

// Error — contiene el mensaje
class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

// Sesión cerrada
class AuthUnauthenticated extends AuthState {}

// ── CUBIT ─────────────────────────────────────────────────────
// Recibe acciones y emite estados — nunca toca la UI directamente
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit(this._repository) : super(AuthInitial());

  // Verificar si hay sesión guardada al abrir la app
  Future<void> checkSession() async {
    emit(AuthLoading());
    try {
      final hasSession = await _repository.hasSession();
      if (hasSession) {
        final user = await _repository.getSavedUser();
        if (user != null) {
          emit(AuthAuthenticated(user));
          return;
        }
      }
      emit(AuthUnauthenticated());
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }

  // Login — detecta el rol automáticamente
  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    try {
      final user = await _repository.login(email, password);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  // Logout
  Future<void> logout() async {
    await _repository.logout();
    emit(AuthUnauthenticated());
  }
}
