import 'package:flutter/material.dart';

import '../../models/filtro_catalogo.dart';
import '../../models/producto.dart';
import 'cuadricula_productos.dart';
import 'fila_productores.dart';
import 'filtros_categoria.dart';
import 'sin_resultados.dart';

/// Filtros y productos. Se redibuja cuando cambia el filtro o los favoritos.
class ListaCatalogo extends StatelessWidget {
  const ListaCatalogo({
    super.key,
    required this.productos,
    required this.filtro,
    required this.favoritos,
    required this.disponibles,
    required this.alAbrir,
    required this.alAgregar,
    required this.alAbrirProductor,
  });

  final List<Producto> productos;
  final FiltroCatalogo filtro;
  final ValueNotifier<Set<String>> favoritos;
  final int Function(Producto) disponibles;
  final ValueChanged<Producto> alAbrir;
  final ValueChanged<Producto> alAgregar;
  final ValueChanged<String> alAbrirProductor;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([filtro, favoritos]),
      builder: (context, _) {
        final visibles = filtro.aplicar(productos, favoritos.value);
        return Column(
          children: [
            FiltrosCategoria(productos: productos, filtro: filtro),
            Expanded(
              child: visibles.isEmpty
                  ? SinResultados(
                      mensaje: filtro.soloFavoritos && favoritos.value.isEmpty
                          ? 'Aún no tienes favoritos.\n'
                                'Abre un producto y toca el corazón.'
                          : 'No encontramos productos',
                      alVerTodos: filtro.reiniciar,
                    )
                  : CuadriculaProductos(
                      productos: visibles,
                      favoritos: favoritos.value,
                      encabezado: FilaProductores(
                        productos: productos,
                        alAbrirProductor: alAbrirProductor,
                        compacta: MediaQuery.sizeOf(context).height < 500,
                      ),
                      disponibles: disponibles,
                      alAbrir: alAbrir,
                      alAgregar: alAgregar,
                    ),
            ),
          ],
        );
      },
    );
  }
}
