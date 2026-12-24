import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/calificaciones.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/models/pedido.dart';
import 'package:surca/widgets/estrellas_productor.dart';

Pedido pedido(EstadoPedido estado) => Pedido(
  id: 'p1',
  producto: 'Papa simulada',
  imagen: '',
  cantidad: 1,
  unidad: 'libra',
  precioUnitarioCentavos: 45,
  totalCentavos: 45,
  estado: estado,
  creadoEn: DateTime(2026, 12, 20),
  productor: 'Finca La Esperanza',
);

void main() {
  setUp(() {
    ServicioCuentas.instancia.limpiar();
    Calificaciones.instancia.limpiar();
  });

  testWidgets('solo un pedido entregado se califica y sale el promedio', (
    tester,
  ) async {
    await tester.runAsync(
      () => ServicioCuentas.instancia.iniciarSesion(
        'comprador@surca.test',
        'SurcaComprador1',
      ),
    );
    Widget con(EstadoPedido estado) => MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            const PromedioProductor('Finca La Esperanza'),
            CalificarProductor(pedido: pedido(estado)),
          ],
        ),
      ),
    );

    await tester.pumpWidget(con(EstadoPedido.confirmado));
    expect(find.byKey(const Key('estrella_p1_4')), findsNothing);

    await tester.pumpWidget(con(EstadoPedido.entregado));
    // Sin opiniones no se muestra ningún promedio.
    expect(find.text('4,0'), findsNothing);
    await tester.tap(find.byKey(const Key('estrella_p1_4')));
    await tester.pump();
    expect(find.text('4,0'), findsOneWidget);
    expect(find.text('Tu calificación'), findsOneWidget);
    expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });
}
