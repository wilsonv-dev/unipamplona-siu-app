import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unipamplona_siu/core/di/injection.dart';
import 'package:unipamplona_siu/data/repositories/auth_repository.dart';
import 'package:unipamplona_siu/presentation/blocs/auth/auth_cubit.dart';
import 'package:unipamplona_siu/app.dart';

void main() {
  testWidgets('Prueba básica de inicialización de la app', (
    WidgetTester tester,
  ) async {
    // 1. Inicializa las dependencias antes del test si es necesario
    // Nota: En entornos de test reales solemos usar mocks, pero esto evitará el error inmediato.
    setupDependencies();

    // 2. Infla el árbol de widgets usando tu estructura real
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthCubit(sl<AuthRepository>())..checkSession(),
        child: const App(),
      ),
    );

    // Tu lógica de verificación de test aquí...
  });
}
