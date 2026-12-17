import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/almacen_pagos.dart';
import 'package:surca/data/almacen_pedidos.dart';
import 'package:surca/data/productos_ejemplo.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/models/pedido.dart';
import 'package:surca/screens/datos_bancarios_screen.dart';
import 'package:surca/widgets/productor/revision_comprobante.dart';

import 'ayudas.dart';

/// Bytes cualquiera que hacen de captura (simulada).
final capturaSimulada = Uint8List.fromList([1, 2, 3, 4]);

final pedidoEjemplo = Pedido(
  id: 'p1',
  producto: 'Papa chola',
  imagen: '',
  cantidad: 1,
  unidad: 'libra',
  precioUnitarioCentavos: 45,
  totalCentavos: 45,
  estado: EstadoPedido.enviado,
  creadoEn: DateTime(2026, 12, 1),
);

void main() {
  setUp(() {
    ServicioCuentas.instancia.limpiar();
    AlmacenPedidos.instancia.limpiar();
    AlmacenPagos.instancia.limpiar();
    AlmacenPagos.elegirComprobante = (_) async => capturaSimulada;
  });

  test('con transferencia no se despacha hasta validar el comprobante', () {
    final pagos = AlmacenPagos.instancia;
    pagos.registrarPago(
      'p1',
      PagoPedido(
        forma: FormaDePago.transferencia,
        comprobante: capturaSimulada,
      ),
    );
    pagos.registrarPago('p2', const PagoPedido(forma: FormaDePago.alRecibir));
    expect(pagos.pagoDe('p1')!.permiteDespachar, isFalse);
    expect(pagos.pagoDe('p2')!.permiteDespachar, isTrue);
    expect(pagos.porRevisar(['p1', 'p2']), 1);

    pagos.revisar('p1', EstadoComprobante.rechazado);
    expect(pagos.pagoDe('p1')!.permiteDespachar, isFalse);
    pagos.revisar('p1', EstadoComprobante.valido);
    expect(pagos.pagoDe('p1')!.permiteDespachar, isTrue);
    expect(pagos.porRevisar(['p1', 'p2']), 0);
  });

  testWidgets('comprar por transferencia pide el comprobante', (tester) async {
    await abrirIngreso(tester);
    await registrar(tester);
    await tester.ensureVisible(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hacer pedido'));
    await tester.pumpAndSettle();

    // En el teléfono el resumen va arriba y las formas de pago debajo.
    await tester.scrollUntilVisible(
      find.text('Transferencia bancaria'),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('lista_pago')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Pago al recibir (efectivo)'), findsOneWidget);
    expect(find.text('Pago con QR Surca'), findsNothing);
    await tester.tap(find.text('Transferencia bancaria'));
    await tester.pumpAndSettle();
    // Los datos de la cuenta (de muestra) del productor, más abajo.
    await tester.scrollUntilVisible(
      find.text('Subir comprobante'),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('lista_pago')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Transfiere a Finca La Esperanza'), findsOneWidget);
    expect(find.text('0000001111'), findsOneWidget);

    // Sin comprobante no deja confirmar.
    await tester.tap(find.text('Confirmar compra'));
    await tester.pump();
    expect(
      find.text('Sube el comprobante de cada transferencia.'),
      findsOneWidget,
    );
    expect(find.text('Resumen de tu compra'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));

    final subir = find.text('Subir comprobante');
    await tester.ensureVisible(subir);
    await tester.tap(subir);
    await tester.pumpAndSettle();
    expect(find.text('Comprobante listo'), findsOneWidget);

    // Se puede ver en grande y borrar desde ahí.
    const productor = 'Finca La Esperanza';
    final ampliar = find.byKey(const Key('ampliar_comprobante_$productor'));
    await tester.ensureVisible(ampliar);
    await tester.pumpAndSettle();
    // En la pantalla de prueba la barra inferior tapa la mitad de abajo.
    await tester.tapAt(tester.getTopLeft(ampliar) + const Offset(20, 12));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byKey(const Key('eliminar_comprobante_ampliado')));
    await tester.pumpAndSettle();
    expect(find.text('Comprobante listo'), findsNothing);
    expect(find.text('Subir comprobante'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));

    // También con el botón Eliminar de la tarjeta.
    await tester.tap(find.text('Subir comprobante'));
    await tester.pumpAndSettle();
    final eliminar = find.byKey(const Key('eliminar_comprobante_$productor'));
    await tester.ensureVisible(eliminar);
    await tester.drag(
      find.byKey(const Key('lista_pago')),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(eliminar);
    await tester.pumpAndSettle();
    expect(find.text('Subir comprobante'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));

    await tester.tap(find.text('Subir comprobante'));
    await tester.pumpAndSettle();
    expect(find.text('Comprobante listo'), findsOneWidget);

    await tester.tap(find.text('Confirmar compra'));
    await tester.pumpAndSettle();
    expect(find.text('¡Pedido enviado!'), findsOneWidget);

    // Queda un comprobante por revisar para el productor.
    final ids = AlmacenPedidos.instancia
        .paraProductos({productosEjemplo.first.id})
        .map((r) => r.pedido.id);
    expect(AlmacenPagos.instancia.porRevisar(ids), 1);
  });

  testWidgets('el productor valida el comprobante', (tester) async {
    AlmacenPagos.instancia.registrarPago(
      'p1',
      PagoPedido(
        forma: FormaDePago.transferencia,
        comprobante: capturaSimulada,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: AlmacenPagos.instancia,
            builder: (_, _) => SeccionPago(
              pedido: pedidoEjemplo,
              comprador: 'Comprador de prueba',
            ),
          ),
        ),
      ),
    );
    expect(
      find.text('Transferencia bancaria · Comprobante por revisar'),
      findsOneWidget,
    );

    await tester.tap(find.text('Revisar comprobante'));
    await tester.pumpAndSettle();
    expect(find.text('Comprobante de Comprador de prueba'), findsOneWidget);
    await tester.tap(find.text('Sí, el dinero llegó'));
    await tester.pumpAndSettle();

    expect(
      AlmacenPagos.instancia.pagoDe('p1')!.estado,
      EstadoComprobante.valido,
    );
    expect(
      find.text('Transferencia bancaria · Pago verificado'),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('el productor guarda sus datos bancarios', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DatosBancariosScreen(nombreLocal: 'Mi finca')),
    );
    await tester.enterText(
      find.byKey(const Key('titular_cuenta')),
      'Ana Pérez',
    );
    await tester.enterText(find.byKey(const Key('banco_cuenta')), 'Banco X');
    await tester.enterText(find.byKey(const Key('numero_cuenta')), '12ab34');
    await tester.tap(find.text('Corriente'));
    final guardar = find.text('Guardar');
    await tester.ensureVisible(guardar);
    await tester.tap(guardar);
    await tester.pump();
    // Solo se aceptan dígitos: "1234" es muy corto.
    expect(
      find.text('El número debe tener al menos 6 dígitos.'),
      findsOneWidget,
    );
    expect(AlmacenPagos.instancia.cuentaDe('Mi finca'), isNull);
    await tester.pumpAndSettle(const Duration(seconds: 4));

    await tester.enterText(
      find.byKey(const Key('numero_cuenta')),
      '2200123456',
    );
    await tester.ensureVisible(guardar);
    await tester.tap(guardar);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    final cuenta = AlmacenPagos.instancia.cuentaDe('Mi finca')!;
    expect(cuenta.titular, 'Ana Pérez');
    expect(cuenta.tipo, TipoCuenta.corriente);
    expect(cuenta.numero, '2200123456');
  });
}
