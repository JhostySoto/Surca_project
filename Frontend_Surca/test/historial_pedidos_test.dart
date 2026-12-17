import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/almacen_pedidos.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/screens/pedidos_screen.dart';

// Con los pedidos simulados: dos en camino y uno entregado en noviembre.
void main() {
  setUp(AlmacenPedidos.instancia.limpiar);

  testWidgets('Mis pedidos separa los activos del historial', (tester) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: PedidosScreen(api: ApiSimulada(demora: Duration.zero)),
      ),
    );
    await tester.pumpAndSettle();

    // Primero se ven solo los que siguen en camino.
    expect(find.text('Activos (2)'), findsOneWidget);
    expect(find.text('Papa chola'), findsOneWidget);
    expect(find.text('Mango'), findsOneWidget);
    expect(find.text('Huevos de campo'), findsNothing);

    // El historial de entregados va agrupado por mes.
    await tester.tap(find.byKey(const Key('filtro_entregados')));
    await tester.pumpAndSettle();
    expect(find.text('Huevos de campo'), findsOneWidget);
    expect(find.text('Noviembre 2026'), findsOneWidget);
    expect(find.text('Papa chola'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('filtro_rechazados')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filtro_rechazados')));
    await tester.pumpAndSettle();
    expect(find.text('No tienes pedidos rechazados.'), findsOneWidget);
  });
}
