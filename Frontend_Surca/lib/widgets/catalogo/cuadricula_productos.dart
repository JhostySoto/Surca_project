import 'package:flutter/material.dart';

import '../../models/producto.dart';
import '../tarjeta_producto.dart';
import 'riel_catalogo.dart';

/// Dos columnas en el teléfono; más si la pantalla es ancha.
class CuadriculaProductos extends StatelessWidget {
  const CuadriculaProductos({
    super.key,
    required this.productos,
    required this.favoritos,
    required this.disponibles,
    required this.alAbrir,
    required this.alAgregar,
    this.encabezado,
  });

  final List<Producto> productos;
  final Set<String> favoritos;
  final int Function(Producto) disponibles;
  final ValueChanged<Producto> alAbrir;
  final ValueChanged<Producto> alAgregar;

  /// Va arriba de los productos y se desplaza con ellos.
  final Widget? encabezado;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, espacio) {
        const margen = 20.0;
        const hueco = 12.0;
        final ancho = espacio.maxWidth - margen * 2;
        // Acostado entran más columnas, así cada tarjeta es más baja.
        final bajo = MediaQuery.sizeOf(context).height < 500;
        // En computadora las tarjetas son más anchas y los nombres no se cortan.
        final tarjeta = RielCatalogo.deComputadora(context) ? 270 : 190;
        final columnas = (ancho / tarjeta).ceil().clamp(2, 6);
        final anchoTarjeta = (ancho - hueco * (columnas - 1)) / columnas;
        final escala = MediaQuery.textScalerOf(context);
        // Acostado las tarjetas van en horizontal, con la foto al lado de los
        // textos, y caben dos o tres por fila. En vertical, foto arriba y los
        // textos debajo, que crecen con la letra grande.
        final delegado = bajo
            ? SliverGridDelegateWithMaxCrossAxisExtent(
                // Con letra muy grande va una tarjeta por fila, para que el
                // nombre y el productor tengan ancho.
                maxCrossAxisExtent: escala.scale(100) > 130 ? 2000 : 400,
                mainAxisSpacing: hueco,
                crossAxisSpacing: hueco,
                mainAxisExtent: 44 + escala.scale(100),
              )
            : SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columnas,
                mainAxisSpacing: hueco,
                crossAxisSpacing: hueco,
                // En computadora la foto va apaisada, para que el precio y el
                // botón se vean sin desplazarse.
                // En el teléfono los textos son más chicos y la tarjeta, más
                // baja.
                mainAxisExtent: MediaQuery.sizeOf(context).width < 600
                    ? anchoTarjeta * 0.8 + escala.scale(96)
                    : anchoTarjeta *
                              (RielCatalogo.deComputadora(context) ? 0.7 : 1) +
                          escala.scale(122),
              );
        return CustomScrollView(
          slivers: [
            if (encabezado != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(margen, 4, margen, 0),
                sliver: SliverToBoxAdapter(child: encabezado),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(margen, 8, margen, 20),
              sliver: SliverGrid(
                gridDelegate: delegado,
                delegate: SliverChildBuilderDelegate((context, i) {
                  final base = productos[i];
                  final producto = base.copyWith(
                    esFavorito: favoritos.contains(base.id),
                  );
                  return TarjetaProducto(
                    producto: producto,
                    horizontal: bajo,
                    onTap: () => alAbrir(producto),
                    alAgregar: disponibles(producto) > 0
                        ? () => alAgregar(producto)
                        : null,
                  );
                }, childCount: productos.length),
              ),
            ),
          ],
        );
      },
    );
  }
}
