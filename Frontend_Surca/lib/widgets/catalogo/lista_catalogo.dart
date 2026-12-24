import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../../l10n/traductor.dart';
import '../../models/filtro_catalogo.dart';
import '../../models/producto.dart';
import 'cuadricula_productos.dart';
import 'fila_productores.dart';
import 'filtros_categoria.dart';
import 'menu_orden.dart';
import 'riel_catalogo.dart';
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
        // En computadora las categorías van centradas, en varias
        // líneas, y se desplazan junto con los productos.
        final amplio = RielCatalogo.deComputadora(context);
        final categorias = FiltrosCategoria(
          productos: productos,
          filtro: filtro,
          centrados: amplio,
        );
        final orden = visibles.length > 1
            ? MenuOrden(filtro: filtro, compacto: !amplio)
            : null;
        final productores = FilaProductores(
          productos: productos,
          alAbrirProductor: alAbrirProductor,
          compacta: MediaQuery.sizeOf(context).height < 500,
          amplia: amplio,
          // En computadora el orden va arriba, junto al título.
          accion: amplio ? orden : null,
        );
        final colores = Theme.of(context).colorScheme;
        // Con 0, 1 o varios, según el mensaje plural.
        final cantidad = context.textos.cantidadResultados(visibles.length);
        final resultados = Padding(
          padding: EdgeInsets.symmetric(horizontal: amplio ? 4 : 24),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    if (amplio)
                      Text(
                        'Productos frescos'.tr,
                        style: TextStyle(
                          fontFamily: 'NotoSerif',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: colores.primary,
                        ),
                      ),
                    if (amplio)
                      Text(
                        '•',
                        style: TextStyle(
                          color: colores.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    Text(
                      cantidad,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontSize: amplio ? 14 : null,
                        color: colores.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
              if (!amplio && orden != null)
                Flexible(
                  // A la derecha del todo, aunque le sobre lugar.
                  child: Align(
                    alignment: Alignment.centerRight,
                    heightFactor: 1,
                    child: orden,
                  ),
                ),
            ],
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!amplio)
              categorias
            else if (visibles.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: categorias,
              ),
            if (!amplio || visibles.isEmpty) resultados,
            Expanded(
              child: visibles.isEmpty
                  ? SinResultados(
                      mensaje: filtro.soloFavoritos && favoritos.value.isEmpty
                          ? context.textos.sinFavoritos
                          : context.textos.sinResultados,
                      alVerTodos: filtro.reiniciar,
                    )
                  : CuadriculaProductos(
                      productos: visibles,
                      favoritos: favoritos.value,
                      encabezado: amplio
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                categorias,
                                const SizedBox(height: 18),
                                productores,
                                resultados,
                              ],
                            )
                          : productores,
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
