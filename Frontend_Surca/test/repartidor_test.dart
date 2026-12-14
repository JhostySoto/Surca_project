import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/screens/repartidor_screen.dart';
import 'package:surca/widgets/cobro/resumen_cobro.dart';

void main() {
  test('los montos escritos a mano se leen en centavos', () {
    expect(centavosDeTexto('10'), 1000);
    expect(centavosDeTexto('7,25'), 725);
    expect(centavosDeTexto('7.5'), 750);
    expect(centavosDeTexto(''), isNull);
    expect(centavosDeTexto('abc'), isNull);
  });

  testWidgets('el repartidor cobra en efectivo y registra la entrega', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: RepartidorScreen()));

    expect(find.text('Entrega en progreso'), findsOneWidget);
    expect(find.text('Granja El Mirador'), findsOneWidget);

    // En el teléfono el botón se ve sin tener que bajar.
    expect(find.text('Confirmar llegada').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Confirmar llegada'));
    await tester.pumpAndSettle();
    expect(find.text('Cobro de pedido'), findsOneWidget);
    expect(find.text(r'$7,25'), findsOneWidget);

    // Sin monto no deja registrar.
    await tester.tap(find.text('Registrar cobro y entrega'));
    await tester.pump();
    expect(find.text('Escribe cuánto te entregó el cliente'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '10');
    await tester.pump();
    expect(find.text(r'$2,75'), findsOneWidget);

    await tester.tap(find.text('Registrar cobro y entrega'));
    await tester.pumpAndSettle();
    expect(find.text('Entregado'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
