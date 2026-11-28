import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/almacen_pedidos.dart';
import 'package:surca/data/productos_ejemplo.dart';
import 'package:surca/data/servicio_cuentas.dart';

import 'ayudas.dart';

Future<void> entrar(WidgetTester tester) async {
  // Medidas del teléfono de pruebas.
  tester.view.physicalSize = const Size(360, 804);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await abrirIngreso(tester);
  await registrar(tester);
}

Future<void> tocar(WidgetTester tester, Finder donde) async {
  // En las pruebas la letra es más ancha: puede haber que desplazar.
  await tester.ensureVisible(donde);
  await tester.pumpAndSettle();
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    ServicioCuentas.instancia.limpiar();
    AlmacenPedidos.instancia.limpiar();
  });

  testWidgets('la búsqueda ignora tildes y se puede limpiar', (tester) async {
    await entrar(tester);
    await tester.enterText(find.byKey(const Key('campo_busqueda')), 'platano');
    await tester.pumpAndSettle();
    expect(find.text('Plátano verde'), findsOneWidget);
    expect(find.text('Papa chola'), findsNothing);

    await tester.enterText(find.byKey(const Key('campo_busqueda')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No encontramos productos'), findsOneWidget);
    await tocar(tester, find.text('Ver todos'));
    expect(find.text('Papa chola'), findsOneWidget);
  });

  testWidgets('los filtros y las categorías muestran solo lo elegido', (
    tester,
  ) async {
    await entrar(tester);
    await tocar(tester, find.widgetWithText(ChoiceChip, 'Frutas'));
    expect(find.text('Mango'), findsOneWidget);
    expect(find.text('Papa chola'), findsNothing);

    await tocar(tester, find.text('Categorías'));
    await tocar(tester, find.text('Lácteos'));
    expect(find.text('Queso fresco'), findsOneWidget);
    expect(find.text('Mango'), findsNothing);
  });

  testWidgets('lo agregado al carrito se pide y sale en Pedidos', (
    tester,
  ) async {
    await entrar(tester);
    final mas = find.byTooltip('Agregar Papa chola al carrito');
    await tocar(tester, mas);
    await tocar(tester, mas);
    await tocar(tester, find.byTooltip('Mi carrito'));
    expect(find.text(r'Total: $0,90'), findsOneWidget);

    await tocar(tester, find.text('Hacer pedido'));
    await tocar(tester, find.text('Confirmar'));
    expect(find.text('¡Pedido enviado!'), findsOneWidget);
    expect(find.bySemanticsLabel('Canasta con tu pedido'), findsOneWidget);
    await tocar(tester, find.text('Ver mis pedidos'));

    expect(find.text('Mis pedidos'), findsOneWidget);
    expect(find.text(r'Total $0,90'), findsOneWidget);
    expect(AlmacenPedidos.instancia.pedidas(productosEjemplo.first.id), 2);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Fresco de Loja'), findsOneWidget);
    // El carrito quedó vacío.
    await tocar(tester, find.byTooltip('Mi carrito'));
    expect(find.textContaining('Tu carrito está vacío'), findsOneWidget);
  });

  testWidgets('el carrito suma, resta y elimina productos', (tester) async {
    await entrar(tester);
    await tocar(tester, find.byTooltip('Agregar Papa chola al carrito'));
    await tocar(tester, find.byTooltip('Agregar Mango al carrito'));
    await tocar(tester, find.byTooltip('Mi carrito'));
    expect(find.text(r'Total: $0,95'), findsOneWidget);

    await tocar(tester, find.byTooltip('Sumar uno de Mango'));
    expect(find.text(r'Total: $1,45'), findsOneWidget);
    await tocar(tester, find.byTooltip('Eliminar Mango'));
    expect(find.text(r'Total: $0,45'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Al cancelar no se envía nada.
    await tocar(tester, find.text('Hacer pedido'));
    expect(find.text('¿Confirmas tu pedido?'), findsOneWidget);
    await tocar(tester, find.text('Cancelar'));
    expect(AlmacenPedidos.instancia.pedidas(productosEjemplo.first.id), 0);
  });

  testWidgets('el perfil lleva a pedidos, favoritos y configuración', (
    tester,
  ) async {
    await entrar(tester);
    await tocar(tester, find.text('Perfil'));
    expect(find.text('Mi Perfil'), findsOneWidget);
    expect(find.text('Persona de Prueba'), findsOneWidget);

    await tocar(tester, find.text('Mis Productos Favoritos'));
    expect(find.textContaining('Aún no tienes favoritos'), findsOneWidget);
    await tocar(tester, find.text('Ver todos'));

    await tocar(tester, find.text('Papa chola'));
    await tocar(tester, find.text('Marcar como favorito'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocar(tester, find.text('Perfil'));
    await tocar(tester, find.text('Mis Productos Favoritos'));
    expect(find.text('Papa chola'), findsOneWidget);
    expect(find.text('Mango'), findsNothing);

    await tocar(tester, find.text('Perfil'));
    await tocar(tester, find.text('Historial de Pedidos'));
    expect(find.text('Mis pedidos'), findsOneWidget);

    await tocar(tester, find.text('Perfil'));
    await tocar(tester, find.text('Configuración'));
    await tocar(tester, find.text('Tus datos personales'));
    expect(find.text('Entendido'), findsOneWidget);
  });

  testWidgets('con letra grande la cuadrícula no se desborda', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await entrar(tester);
    expect(find.text('Papa chola'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
