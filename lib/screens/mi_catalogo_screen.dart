import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';
import '../widgets/acceso_prediccion.dart';
import '../widgets/boton_salir.dart';
import '../widgets/carga_datos.dart';
import '../widgets/ilustracion_cultivo.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/selector_modo.dart';
import 'demanda_screen.dart';
import 'publicar_producto_screen.dart';

/// Catálogo del productor: sus productos y el botón para publicar otro.
class MiCatalogoScreen extends StatefulWidget {
  const MiCatalogoScreen({super.key, this.api});

  static const ruta = '/mi-catalogo';

  /// Permite pasar otra API en las pruebas.
  final ApiSimulada? api;

  @override
  State<MiCatalogoScreen> createState() => _MiCatalogoScreenState();
}

class _MiCatalogoScreenState extends State<MiCatalogoScreen> {
  late final ApiSimulada _api = widget.api ?? ApiSimulada();

  // Al cambiar este número se vuelve a pedir la lista.
  int _version = 0;

  void _cambiarModo(ModoSimulado modo) {
    setState(() {
      _api.modo = modo;
      _version++;
    });
  }

  Future<void> _publicar() async {
    final publicado = await Navigator.of(context).push<Producto>(
      MaterialPageRoute(builder: (_) => PublicarProductoScreen(api: _api)),
    );
    if (!mounted || publicado == null) return;
    setState(() => _version++);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${publicado.nombre} se publicó')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi catálogo'),
        actionsIconTheme: const IconThemeData(color: SurcaColors.marron),
        actions: [
          SelectorModo(actual: _api.modo, alElegir: _cambiarModo),
          const BotonSalir(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _publicar,
        backgroundColor: SurcaColors.verdeOscuro,
        foregroundColor: SurcaColors.crema,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Publicar producto', style: TextStyle(fontSize: 17)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: AccesoPrediccion(
              alTocar: () =>
                  Navigator.of(context).pushNamed(DemandaScreen.ruta),
            ),
          ),
          Expanded(child: _lista()),
        ],
      ),
    );
  }

  Widget _lista() => CargaDatos<List<Producto>>(
    key: ValueKey(_version),
    cargar: _api.obtenerMisProductos,
    estaVacio: (productos) => productos.isEmpty,
    textoCarga: 'Cargando tus productos…',
    tituloVacio: 'Aún no publicas productos',
    textoVacio: 'Toca «Publicar producto» para que los compradores te vean.',
    vacio: (_) => const _CatalogoVacio(),
    conDatos: (context, productos) => ListView.separated(
      // El espacio de abajo evita que el botón tape el último producto.
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 104),
      itemCount: productos.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _TarjetaPropia(
        producto: productos[i],
        disponibles: _api.disponibles(productos[i]),
      ),
    ),
  );
}

/// Invitación a publicar el primer producto.
class _CatalogoVacio extends StatelessWidget {
  const _CatalogoVacio();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SingleChildScrollView(
        // El espacio de abajo evita que el botón tape el texto.
        padding: EdgeInsets.fromLTRB(32, 20, 32, 100),
        child: Column(
          children: [
            IlustracionCultivo(),
            SizedBox(height: 18),
            Text(
              '¡Tu catálogo está listo para crecer!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: SurcaColors.verdeOscuro,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Aún no publicas productos. Toca «Publicar producto» para que '
              'los compradores de Loja te vean.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                height: 1.4,
                color: SurcaColors.marron,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaPropia extends StatelessWidget {
  const _TarjetaPropia({required this.producto, required this.disponibles});

  final Producto producto;
  final int disponibles;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SurcaColors.blanco,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SurcaColors.borde, width: 1.5),
      ),
      child: Row(
        children: [
          ImagenProducto(
            ruta: producto.imagen,
            nombre: producto.nombre,
            ancho: 72,
            alto: 72,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: SurcaColors.verdeOscuro,
                  ),
                ),
                Text(
                  producto.precioTexto,
                  style: const TextStyle(
                    fontSize: 17,
                    color: SurcaColors.marron,
                  ),
                ),
                Text(
                  disponibles > 0 ? 'Disponibles: $disponibles' : 'Agotado',
                  style: const TextStyle(
                    fontSize: 15,
                    color: SurcaColors.marron,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
