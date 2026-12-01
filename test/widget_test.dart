import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:frizalia/main.dart';
import 'package:frizalia/Screens/splash_screen.dart';
import 'package:frizalia/Screens/login_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets(
    'Frizalia muestra el Splash y navega al Login sin sesión guardada',
    (WidgetTester tester) async {
      // Iniciar la aplicación.
      await tester.pumpWidget(const FrizaliaApp());

      // Verificar la pantalla de bienvenida.
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('Frizalia'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Esperar el tiempo establecido en el Splash.
      await tester.pump(const Duration(milliseconds: 700));

      // Esperar a que termine la navegación.
      await tester.pumpAndSettle();

      // Verificar que se muestra el inicio de sesión.
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.text('Crear una cuenta'), findsOneWidget);
    },
  );
}
