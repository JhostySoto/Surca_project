import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/carrito.dart';
import 'package:surca/data/productos_ejemplo.dart';
import 'package:surca/screens/carrito_screen.dart';
import 'package:surca/screens/detalle_producto_screen.dart';
import 'package:surca/tema/tema_app.dart';
import 'package:surca/widgets/imagen_producto.dart';

void main() {
  final papa = productosEjemplo.first;

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla,
    Size tamano,
    double letra, {
    ThemeData? tema,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = tamano;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: tema ?? temaClaro,
        builder: (context, hijo) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(letra)),
          child: hijo!,
        ),
        home: pantalla,
      ),
    );
    await tester.pumpAndSettle();
  }

  Carrito carritoConTres() {
    final carrito = Carrito();
    for (final p in productosEjemplo.take(3)) {
      carrito.agregar(p, disponibles: p.cantidadDisponible);
    }
    return carrito;
  }

  for (final (nombre, tamano, letra) in [
    ('vertical', const Size(360, 800), 1.0),
    ('vertical con letra grande', const Size(360, 800), 2.0),
    ('acostado', const Size(800, 360), 1.0),
    ('acostado con letra grande', const Size(800, 360), 2.0),
    ('tableta', const Size(1280, 800), 1.0),
  ]) {
    testWidgets('el detalle no se desborda: $nombre', (tester) async {
      await abrir(
        tester,
        DetalleProductoScreen(producto: papa, api: ApiSimulada()),
        tamano,
        letra,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('el carrito no se desborda: $nombre', (tester) async {
      final carrito = carritoConTres();
      addTearDown(carrito.dispose);
      await abrir(
        tester,
        CarritoScreen(carrito: carrito, api: ApiSimulada()),
        tamano,
        letra,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'el detalle pone la foto arriba con menos de 600 y a un lado desde 600',
    (tester) async {
      await abrir(
        tester,
        DetalleProductoScreen(producto: papa, api: ApiSimulada()),
        const Size(400, 800),
        1,
      );
      final foto = find.byType(ImagenProducto);
      final precio = find.text(papa.precioTexto);
      // Angosto: la foto queda encima del precio.
      expect(
        tester.getBottomLeft(foto).dy,
        lessThanOrEqualTo(tester.getTopLeft(precio).dy),
      );

      tester.view.physicalSize = const Size(900, 500);
      await tester.pumpAndSettle();
      // Ancho: la foto queda a la izquierda del precio.
      expect(
        tester.getTopRight(foto).dx,
        lessThanOrEqualTo(tester.getTopLeft(precio).dx),
      );
    },
  );

  testWidgets('el detalle se ve en el tema oscuro sin errores', (tester) async {
    await abrir(
      tester,
      DetalleProductoScreen(producto: papa, api: ApiSimulada()),
      const Size(360, 800),
      1,
      tema: temaOscuro,
    );
    expect(tester.takeException(), isNull);
  });
}
