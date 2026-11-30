import 'package:flutter/material.dart';

import '../../models/producto.dart';
import '../tarjeta_producto.dart';

/// Dos columnas en el teléfono; más si la pantalla es ancha.
class CuadriculaProductos extends StatelessWidget {
  const CuadriculaProductos({
    super.key,
    required this.productos,
    required this.favoritos,
    required this.disponibles,
    required this.alAbrir,
    required this.alAgregar,
  });

  final List<Producto> productos;
  final Set<String> favoritos;
  final int Function(Producto) disponibles;
  final ValueChanged<Producto> alAbrir;
  final ValueChanged<Producto> alAgregar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, espacio) {
        const margen = 20.0;
        const hueco = 12.0;
        final ancho = espacio.maxWidth - margen * 2;
        final columnas = (ancho / 190).ceil().clamp(2, 4);
        final anchoTarjeta = (ancho - hueco * (columnas - 1)) / columnas;
        // Foto casi cuadrada más los textos, que crecen con la letra grande.
        final textos = MediaQuery.textScalerOf(context).scale(104);
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(margen, 8, margen, 20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnas,
            mainAxisSpacing: hueco,
            crossAxisSpacing: hueco,
            mainAxisExtent: anchoTarjeta + textos,
          ),
          itemCount: productos.length,
          itemBuilder: (context, i) {
            final base = productos[i];
            final producto = base.copyWith(
              esFavorito: favoritos.contains(base.id),
            );
            return TarjetaProducto(
              producto: producto,
              onTap: () => alAbrir(producto),
              alAgregar: disponibles(producto) > 0
                  ? () => alAgregar(producto)
                  : null,
            );
          },
        );
      },
    );
  }
}
