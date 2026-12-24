import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/l10n/traductor.dart';
import 'package:surca/main.dart';

void main() {
  tearDown(() => ControlIdioma.instancia.value = const Locale('es'));

  test('traduce poniendo los datos en su lugar', () {
    expect('Total: {0}'.trCon([r'$1,95']), r'Total: $1,95');
    ControlIdioma.instancia.alternar();
    expect('Iniciar sesión'.tr, 'Sign in');
    expect('Pedido #{0}'.trCon([2048]), 'Order #2048');
    // Lo que no está en el diccionario se queda como está.
    expect('Papa chola'.tr, 'Papa chola');
  });

  testWidgets('el botón cambia la bienvenida a inglés y de vuelta', (
    tester,
  ) async {
    await tester.pumpWidget(const SurcaApp());
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Explorar productos'), findsOneWidget);

    // Primero está en español; al pulsarlo pasa a inglés.
    await tester.tap(find.text('ES'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Explore products'), findsOneWidget);
    expect(find.text('Explorar productos'), findsNothing);

    await tester.tap(find.text('EN'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Explorar productos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
