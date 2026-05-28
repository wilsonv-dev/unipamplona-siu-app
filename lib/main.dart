import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'data/repositories/auth_repository.dart';
import 'presentation/blocs/auth/auth_cubit.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Registrar todas las dependencias
  setupDependencies();

  runApp(
    // BlocProvider hace que AuthCubit esté disponible en toda la app
    BlocProvider(
      create: (_) => AuthCubit(sl<AuthRepository>())..checkSession(),
      child: App(),
    ),
  );
}
