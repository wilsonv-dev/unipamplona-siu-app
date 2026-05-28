import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../blocs/auth/auth_cubit.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final state = context.read<AuthCubit>().state;
    if (state is AuthAuthenticated) {
      final role = state.user.role;
      if (role == 'STUDENT') {
        context.go('/student/dashboard');
      } else {
        context.go('/teacher/dashboard');
      }
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          //  Capa de Degradado Vinotinto
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color.fromARGB(
                    255,
                    176,
                    53,
                    53,
                  ).withValues(alpha: 0.75), // Vinotinto arriba
                  const Color.fromARGB(
                    255,
                    0,
                    0,
                    0,
                  ).withValues(alpha: .95), // Vinotinto más oscuro abajo
                ],
              ),
            ),
          ),

          // Contenido Central de Carga
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Esfera flotante con el escudo (Calibrado tal cual el Login)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    width: 140, // Tamaño grande e imponente
                    height: 140,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Center(
                        child: Image.asset(
                          'assets/images/logo.png', // Tu escudo oficial
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Título Institucional Estilizado
                const Text(
                  'UNIVERSIDAD DE PAMPLONA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900, // Ultra negrita para jerarquía
                    letterSpacing: 1.8, // Espaciado elegante entre letras
                  ),
                ),
                const SizedBox(height: 8),

                // Subtítulo en Cursiva con Comillas
                Text(
                  'Cargando',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .75),
                    fontSize: 14,
                    fontStyle:
                        FontStyle.italic, // Cursiva aplicada de forma limpia
                  ),
                ),

                const SizedBox(height: 64),

                // Indicador de carga minimalista en blanco para que contraste con el vinotinto
                const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3, // Línea un toque más delgada y elegante
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
