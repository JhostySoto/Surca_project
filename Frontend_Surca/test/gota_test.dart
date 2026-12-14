import 'package:flutter_test/flutter_test.dart';
import 'package:surca/main.dart';
import 'package:surca/screens/login_screen.dart';

import 'ayudas.dart';

void main() {
  testWidgets('el ingreso se abre con la gota y no de golpe', (tester) async {
    await tester.pumpWidget(const SurcaApp());
    await pasarEntrada(tester);
    await tester.tap(find.text('Iniciar sesión').first);

    // Desde el principio el ingreso ya va dentro de la gota: no hay un fondo
    // vacío mientras se arma.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpAndSettle();
    expect(find.text('Entrar'), findsWidgets);
  });

  testWidgets('volver atrás recoge la gota y deja la bienvenida', (
    tester,
  ) async {
    await tester.pumpWidget(const SurcaApp());
    await pasarEntrada(tester);
    await tester.tap(find.text('Iniciar sesión').first);
    await tester.pumpAndSettle();
    // Desde la bienvenida no hay flecha: se vuelve con el gesto o el navegador.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
}
