import 'package:flutter_test/flutter_test.dart';
import 'package:surca/main.dart';
import 'package:surca/screens/login_screen.dart';

import 'ayudas.dart';

void main() {
  testWidgets('el ingreso se abre con la gota y no de golpe', (tester) async {
    await tester.pumpWidget(const SurcaApp());
    await pasarEntrada(tester);
    await tester.tap(find.text('Iniciar'));

    // Al empezar solo crece el círculo: el ingreso todavía no se arma.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(LoginScreen), findsNothing);

    // Cuando el círculo ya cubrió todo, el ingreso se arma.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Entrar'), findsWidgets);
  });
}
