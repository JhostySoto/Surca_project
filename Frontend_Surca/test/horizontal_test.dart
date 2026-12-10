import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/carrito.dart';
import 'package:surca/data/productos_ejemplo.dart';
import 'package:surca/screens/carrito_screen.dart';
import 'package:surca/screens/catalogo_screen.dart';
import 'package:surca/screens/demanda_screen.dart';
import 'package:surca/screens/detalle_producto_screen.dart';
import 'package:surca/screens/mi_catalogo_screen.dart';
import 'package:surca/screens/pedidos_screen.dart';
import 'package:surca/screens/publicar_producto_screen.dart';
import 'package:surca/tema/tema_app.dart';

/// Un teléfono acostado.
Future<void> acostado(WidgetTester tester, Widget pantalla) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(780, 360);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: temaClaro, home: pantalla));
  await tester.pumpAndSettle();
}

void main() {
  final carrito = Carrito();
  for (final producto in productosEjemplo.take(4)) {
    carrito.agregar(producto, disponibles: 9);
  }

  for (final (nombre, pantalla) in <(String, Widget)>[
    ('catálogo', const CatalogoScreen()),
    (
      'detalle',
      DetalleProductoScreen(
        producto: productosEjemplo.first,
        api: ApiSimulada(),
      ),
    ),
    ('carrito', CarritoScreen(carrito: carrito, api: ApiSimulada())),
    ('pedidos', const PedidosScreen()),
    ('mi catálogo', const MiCatalogoScreen()),
    ('publicar', const PublicarProductoScreen()),
    ('predicción', DemandaScreen(api: ApiSimulada())),
  ]) {
    testWidgets('acostado no se desborda: $nombre', (tester) async {
      await acostado(tester, pantalla);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('acostado se puede llegar al último producto', (tester) async {
    await acostado(tester, const CatalogoScreen());
    final ultimo = find.text(productosEjemplo.last.nombre);
    for (var i = 0; i < 20 && ultimo.hitTestable().evaluate().isEmpty; i++) {
      await tester.dragFrom(const Offset(450, 300), const Offset(0, -200));
      await tester.pumpAndSettle();
    }
    expect(ultimo.hitTestable(), findsOneWidget);
    // Las categorías y el carrito siguen a mano.
    expect(find.byTooltip('Mi carrito').hitTestable(), findsOneWidget);
    expect(find.text('Todos').hitTestable(), findsOneWidget);
  });

  testWidgets('abrir el teclado no quita lo escrito en el buscador', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: temaClaro, home: const CatalogoScreen()),
    );
    await tester.pumpAndSettle();
    final campo = find.byKey(const Key('campo_busqueda'));
    await tester.tap(campo);
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.enterText(campo, 'papa');
    await tester.pumpAndSettle();
    expect(find.text('papa'), findsOneWidget);
  });

  testWidgets('acostado el carrito deja pedir al desplazar', (tester) async {
    await acostado(tester, CarritoScreen(carrito: carrito, api: ApiSimulada()));
    final primero = find.text(productosEjemplo.first.nombre);
    expect(primero.hitTestable(), findsOneWidget);
    // Con poco alto todo se desplaza junto: se baja hasta el botón.
    await tester.scrollUntilVisible(
      find.text('Hacer pedido'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Hacer pedido'), findsOneWidget);
  });
}
