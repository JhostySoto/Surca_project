import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/entrega_ejemplo.dart';
import 'package:surca/data/api_admin.dart';
import 'package:surca/data/disponibilidad.dart';
import 'package:surca/screens/repartidor_screen.dart';

void main() {
  tearDown(AlmacenDisponibilidad.reiniciar);

  for (final (nombre, tamano) in const [
    ('teléfono', Size(400, 900)),
    ('computadora', Size(1280, 760)),
  ]) {
    testWidgets('inactivo no recibe pedidos ($nombre)', (tester) async {
      tester.view.physicalSize = tamano;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: RepartidorScreen()));
      await tester.pump(const Duration(seconds: 1));

      // En el teléfono el interruptor está en Perfil.
      if (tamano.width < 600) {
        await tester.tap(find.text('Perfil'));
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.tap(find.byType(Switch));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Inactivo'), findsOneWidget);

      await tester.tap(find.text('Pedidos').first);
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.text('Estás inactivo. Actívate para recibir pedidos.'),
        findsOneWidget,
      );
    });
  }

  test('el administrador cuenta los repartidores activos', () async {
    final admin = ApiAdminSimulada(demora: Duration.zero);
    final antes = await admin.resumen();
    // Solo los aprobados cuentan: se apaga al que ya está aprobado.
    AlmacenDisponibilidad.guardar(repartidorEjemplo.nombre, false);
    final despues = await admin.resumen();
    expect(
      despues['repartidores_activos'],
      (antes['repartidores_activos'] as int) - 1,
    );
    expect(despues['repartidores'], antes['repartidores']);
  });
}
