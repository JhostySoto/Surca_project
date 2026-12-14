import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/almacen_pedidos.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/carrito.dart';
import 'package:surca/models/pedido.dart';
import 'package:surca/data/productos_ejemplo.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/l10n/textos.dart';
import 'package:surca/l10n/textos_pedidos.dart';
import 'package:surca/screens/carrito_screen.dart';
import 'package:surca/screens/detalle_producto_screen.dart';
import 'package:surca/widgets/avance_pedido.dart';

import 'ayudas.dart';

final papa = productosEjemplo.first;

Future<void> abrirPapa(WidgetTester tester) async {
  await abrirIngreso(tester);
  await registrar(tester);
  // La tarjeta puede quedar debajo de la fila de productores.
  await tester.ensureVisible(find.text('Papa chola'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Papa chola'));
  await tester.pumpAndSettle();
}

Future<void> pedir(WidgetTester tester) async {
  await tester.tap(find.text('Hacer pedido'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Confirmar compra'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    ServicioCuentas.instancia.limpiar();
    AlmacenPedidos.instancia.limpiar();
  });

  testWidgets('hacer un pedido lo muestra en Mis pedidos', (tester) async {
    await abrirPapa(tester);
    await tester.ensureVisible(find.byTooltip('Agregar una unidad'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Agregar una unidad'));
    await tester.tap(find.byTooltip('Agregar una unidad'));
    await tester.pump();
    expect(find.text(r'Total $1,35'), findsOneWidget);

    await pedir(tester);
    expect(find.text('¡Pedido enviado!'), findsOneWidget);

    await tester.tap(find.text('Ver mis pedidos'));
    await tester.pumpAndSettle();
    expect(find.text('Mis pedidos'), findsOneWidget);
    expect(find.text(r'Total $1,35'), findsOneWidget);
  });

  testWidgets('cancelar no crea ningún pedido', (tester) async {
    await abrirPapa(tester);
    await tester.tap(find.text('Hacer pedido'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volver'));
    await tester.pumpAndSettle();
    expect(AlmacenPedidos.instancia.pedidas(papa.id), 0);
  });

  testWidgets('seguir comprando vuelve al catálogo', (tester) async {
    await abrirPapa(tester);
    await pedir(tester);
    await tester.tap(find.text('Seguir comprando'));
    await tester.pumpAndSettle();
    expect(find.text('Fresco de Loja'), findsOneWidget);
    expect(find.byType(DetalleProductoScreen), findsNothing);
  });

  testWidgets('sin conexión avisa y no guarda; al reintentar se guarda uno', (
    tester,
  ) async {
    final api = ApiSimulada(modo: ModoSimulado.error);
    await tester.pumpWidget(
      MaterialApp(
        home: DetalleProductoScreen(producto: papa, api: api),
      ),
    );
    await pedir(tester);
    expect(find.textContaining('No pudimos conectarnos'), findsOneWidget);
    expect(AlmacenPedidos.instancia.pedidas(papa.id), 0);

    api.modo = ModoSimulado.datos;
    await pedir(tester);
    expect(find.text('¡Pedido enviado!'), findsOneWidget);
    expect(AlmacenPedidos.instancia.pedidas(papa.id), 1);
  });

  testWidgets('el carrito envía todos los productos a la vez', (tester) async {
    final carrito = Carrito();
    for (final producto in productosEjemplo.take(3)) {
      carrito.agregar(producto, disponibles: 5);
    }
    final api = ApiSimulada(demora: const Duration(seconds: 2));
    await tester.pumpWidget(
      MaterialApp(
        home: CarritoScreen(carrito: carrito, api: api),
      ),
    );
    // Cada productor tiene su bloque y se avisa que confirman por separado.
    final productores = {for (final p in productosEjemplo.take(3)) p.productor};
    expect(productores.length, greaterThan(1));
    expect(
      find.textContaining('Tu compra es a ${productores.length} productores'),
      findsOneWidget,
    );
    expect(find.text(productores.first), findsOneWidget);
    await tester.tap(find.text('Hacer pedido'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar compra'));
    await tester.pump();
    // Con una sola espera ya están los tres (en fila harían falta seis segundos).
    await tester.pump(const Duration(milliseconds: 2100));
    for (final producto in productosEjemplo.take(3)) {
      expect(AlmacenPedidos.instancia.pedidas(producto.id), 1);
    }
    await tester.pumpAndSettle();
    expect(find.text('¡Pedido enviado!'), findsOneWidget);
    expect(
      find.text('Cada productor revisará y confirmará su parte.'),
      findsOneWidget,
    );
  });

  testWidgets('el avance del pedido explica cada estado', (tester) async {
    final textos = lookupAppLocalizations(const Locale('es'));
    for (final estado in EstadoPedido.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AvancePedido(estado: estado)),
        ),
      );
      expect(find.text(textos.explicacionDe(estado)), findsOneWidget);
      expect(find.text(textos.estado(estado)), findsOneWidget);
      // Un pedido rechazado no muestra los pasos que ya no van a pasar.
      expect(
        find.text('Entregado'),
        estado == EstadoPedido.rechazado ? findsNothing : findsOneWidget,
      );
    }
  });

  testWidgets('enviar dos veces el mismo pedido guarda uno solo', (
    tester,
  ) async {
    final api = ApiSimulada(demora: Duration.zero);
    await tester.runAsync(() async {
      final a = await api.crearPedido(
        producto: papa,
        cantidad: 2,
        claveIdempotencia: 'k1',
      );
      final b = await api.crearPedido(
        producto: papa,
        cantidad: 2,
        claveIdempotencia: 'k1',
      );
      expect(b.id, a.id);
    });
    expect(AlmacenPedidos.instancia.pedidas(papa.id), 2);
  });

  testWidgets('pedir más de lo disponible se rechaza', (tester) async {
    final api = ApiSimulada(demora: Duration.zero);
    await tester.runAsync(() async {
      await expectLater(
        api.crearPedido(
          producto: papa,
          cantidad: papa.cantidadDisponible + 1,
          claveIdempotencia: 'k2',
        ),
        throwsA(isA<ApiException>()),
      );
    });
    expect(AlmacenPedidos.instancia.pedidas(papa.id), 0);
  });
}
