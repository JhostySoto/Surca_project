import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/carrito.dart';
import 'package:surca/models/filtro_catalogo.dart';
import 'package:surca/widgets/catalogo/barra_superior.dart';

void main() {
  for (final ancho in const [1000.0, 1280.0, 1920.0]) {
    testWidgets('la barra de arriba cabe en $ancho y sus botones responden', (
      tester,
    ) async {
      tester.view.physicalSize = Size(ancho, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final filtro = FiltroCatalogo();
      final carrito = Carrito();
      addTearDown(filtro.dispose);
      addTearDown(carrito.dispose);
      int? elegida;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BarraSuperior(
              secciones: const [
                (icono: Icons.grid_view_rounded, texto: 'Catálogo'),
                (icono: Icons.list, texto: 'Categorías'),
                (icono: Icons.receipt_long, texto: 'Pedidos'),
                (icono: Icons.person, texto: 'Perfil'),
              ],
              actual: 0,
              alElegir: (i) => elegida = i,
              filtro: filtro,
              carrito: carrito,
              alBuscar: () {},
              alVerFavoritos: () {},
              alVerCarrito: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Pedidos'));
      expect(elegida, 2);
      await tester.tap(find.byTooltip('Perfil'));
      expect(elegida, 3);
    });
  }
}
