import 'package:flutter/material.dart';

import '../../data/api_simulada.dart';
import '../../data/carrito.dart';
import '../../models/filtro_catalogo.dart';
import '../../models/producto.dart';
import '../carga_datos.dart';
import 'cabecera_catalogo.dart';
import 'campo_busqueda.dart';
import 'lista_catalogo.dart';

/// La sección Catálogo: cabecera, buscador y productos pedidos a la API.
class VistaCatalogo extends StatelessWidget {
  const VistaCatalogo({
    super.key,
    required this.api,
    required this.version,
    required this.filtro,
    required this.favoritos,
    required this.carrito,
    required this.alVerFavoritos,
    required this.alVerCarrito,
    required this.alAbrir,
    required this.alAgregar,
  });

  final ApiSimulada api;

  /// Al cambiar este número se vuelve a pedir el catálogo.
  final int version;
  final FiltroCatalogo filtro;
  final ValueNotifier<Set<String>> favoritos;
  final Carrito carrito;
  final VoidCallback alVerFavoritos;
  final VoidCallback alVerCarrito;
  final ValueChanged<Producto> alAbrir;
  final ValueChanged<Producto> alAgregar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CabeceraCatalogo(
          filtro: filtro,
          carrito: carrito,
          alVerFavoritos: alVerFavoritos,
          alVerCarrito: alVerCarrito,
        ),
        CampoBusqueda(controlador: filtro.busqueda),
        const SizedBox(height: 12),
        Expanded(
          child: CargaDatos<List<Producto>>(
            key: ValueKey(version),
            cargar: api.obtenerProductos,
            estaVacio: (productos) => productos.isEmpty,
            textoCarga: 'Cargando el catálogo…',
            tituloVacio: 'No hay productos todavía',
            textoVacio: 'Vuelve pronto: los productores están publicando.',
            conDatos: (context, productos) => ListaCatalogo(
              productos: productos,
              filtro: filtro,
              favoritos: favoritos,
              disponibles: api.disponibles,
              alAbrir: alAbrir,
              alAgregar: alAgregar,
            ),
          ),
        ),
      ],
    );
  }
}
