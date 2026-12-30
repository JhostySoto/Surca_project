import 'package:flutter/material.dart';

import '../../data/api_simulada.dart';
import '../../data/carrito.dart';
import '../../l10n/textos.dart';
import '../../models/filtro_catalogo.dart';
import '../../models/producto.dart';
import '../carga_datos.dart';
import 'aviso_sin_conexion.dart';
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
    required this.alAbrirProductor,
    this.conBarraSuperior = false,
    this.alReintentar,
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

  /// Con la barra de arriba, aquí queda solo el saludo.
  final bool conBarraSuperior;

  /// Vuelve a pedir el catálogo cuando se está viendo la copia guardada.
  final VoidCallback? alReintentar;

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
          // El paisaje del fondo lo pone la pantalla de afuera.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CabeceraCatalogo(
                filtro: filtro,
                carrito: carrito,
                alVerFavoritos: alVerFavoritos,
                alVerCarrito: alVerCarrito,
                conAcciones: !conBarraSuperior,
              ),
              if (!conBarraSuperior)
                CampoBusqueda(controlador: filtro.busqueda),
            ],
          ),
        SizedBox(height: bajo ? 4 : 12),
        ValueListenableBuilder<DateTime?>(
          valueListenable: api.copiaDesde,
          builder: (context, desde, _) => desde == null
              ? const SizedBox.shrink()
              : AvisoSinConexion(
                  desde: desde,
                  alReintentar: alReintentar ?? () {},
                ),
        ),
        Expanded(
          child: CargaDatos<List<Producto>>(
            key: ValueKey(version),
            cargar: api.obtenerProductos,
            estaVacio: (productos) => productos.isEmpty,
            textoCarga: context.textos.cargandoCatalogo,
            tituloVacio: context.textos.catalogoVacioTitulo,
            textoVacio: context.textos.catalogoVacioTexto,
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
