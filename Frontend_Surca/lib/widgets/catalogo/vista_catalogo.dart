import 'package:flutter/material.dart';

import '../../data/api_simulada.dart';
import '../../data/carrito.dart';
import '../../models/filtro_catalogo.dart';
import '../../models/producto.dart';
import '../carga_datos.dart';
import 'cabecera_catalogo.dart';
import 'campo_busqueda.dart';
import 'fondo_catalogo.dart';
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
    required this.alAbrirProductor,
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
  final ValueChanged<String> alAbrirProductor;

  @override
  Widget build(BuildContext context) {
    // Se mide el alto de la ventana con MediaQuery.sizeOf, que no cambia al
    // abrir el teclado. Con menos de 500 (teléfono acostado) la cabecera se
    // junta en una fila para dejar el alto a los productos, y el carrito sigue
    // siempre a la vista.
    final bajo = MediaQuery.sizeOf(context).height < 500;
    final contenido = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bajo)
          Padding(
            padding: const EdgeInsets.only(top: 4, right: 12),
            child: Row(
              children: [
                Expanded(child: CampoBusqueda(controlador: filtro.busqueda)),
                BotonFavoritos(filtro: filtro, alVerFavoritos: alVerFavoritos),
                BotonCarrito(carrito: carrito, alPulsar: alVerCarrito),
              ],
            ),
          )
        else
          Stack(
            children: [
              // El paisaje termina a media altura del buscador, que queda
              // montado sobre él.
              const Positioned.fill(bottom: 28, child: FondoCatalogo()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CabeceraCatalogo(
                    filtro: filtro,
                    carrito: carrito,
                    alVerFavoritos: alVerFavoritos,
                    alVerCarrito: alVerCarrito,
                  ),
                  CampoBusqueda(controlador: filtro.busqueda),
                ],
              ),
            ],
          ),
        SizedBox(height: bajo ? 4 : 12),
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
              alAbrirProductor: alAbrirProductor,
            ),
          ),
        ),
      ],
    );
    return contenido;
  }
}
