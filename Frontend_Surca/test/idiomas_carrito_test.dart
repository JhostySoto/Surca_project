import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/carrito.dart';
import 'package:surca/data/productos_ejemplo.dart';
import 'package:surca/l10n/textos.dart';
import 'package:surca/l10n/textos_pedidos.dart';
import 'package:surca/screens/carrito_screen.dart';

/// GPE S7 (Deyvi Masache): carrito y pedidos en dos idiomas.
void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('el número de productos usa plural con 0, 1 y varios', () {
    expect(es.carritoProductos(0), 'Sin productos');
    expect(es.carritoProductos(1), '1 producto');
    expect(es.carritoProductos(3), '3 productos');
    expect(en.carritoProductos(0), 'No products');
    expect(en.carritoProductos(1), '1 product');
    expect(en.carritoProductos(3), '3 products');
  });

  test('las unidades se ponen en plural', () {
    expect(es.cantidadDe(1, 'libra'), '1 libra');
    expect(es.cantidadDe(5, 'libra'), '5 libras');
    expect(en.cantidadDe(5, 'libra'), '5 pounds');
    expect(en.cantidadDe(1, 'cubeta'), '1 tray');
    // Una unidad nueva que no está en el ARB se muestra como llega.
    expect(es.cantidadDe(2, 'atado'), '2 (atado)');
  });

  test('los montos tienen el formato de cada idioma', () {
    expect(es.total(90), r'Total: $0,90');
    expect(es.total(123450), r'Total: $1.234,50');
    expect(en.total(123450), r'Total: $1,234.50');
    expect(en.precioDe(125, 'libra'), r'$1.25 per pound');
  });

  test('la fecha del pedido sale en el idioma de la persona', () {
    final fecha = DateTime(2026, 12, 9);
    expect(es.cantidadYFecha('5 libras', fecha), '5 libras · 9 dic');
    expect(en.cantidadYFecha('5 pounds', fecha), '5 pounds · Dec 9');
  });

  testWidgets('con el teléfono en inglés el carrito cambia', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en');
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    final carrito = Carrito()..agregar(productosEjemplo.first, disponibles: 5);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CarritoScreen(carrito: carrito, api: ApiSimulada()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My cart'), findsOneWidget);
    expect(find.text('1 product'), findsOneWidget);
    expect(find.text('Place order'), findsOneWidget);
    expect(find.textContaining('Total: \$'), findsOneWidget);
    expect(find.text('Hacer pedido'), findsNothing);
  });
}
