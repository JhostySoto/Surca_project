import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import '../models/producto.dart';
import '../widgets/acceso_prediccion.dart';
import '../widgets/boton_salir.dart';
import '../widgets/carga_datos.dart';
import '../widgets/ilustracion_cultivo.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/selector_modo.dart';
import 'datos_productor_screen.dart';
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

  Future<void> _editarLocal() async {
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const DatosProductorScreen(editando: true),
      ),
    );
    if (!mounted || guardado != true) return;
    // Los productos nuevos saldrán con el nombre del local actualizado.
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Datos de tu local guardados')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi catálogo'),
        actionsIconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.secondary,
        ),
        actions: [
          IconButton(
            tooltip: 'Datos de mi local',
            icon: const Icon(Icons.storefront_outlined),
            onPressed: _editarLocal,
          ),
          SelectorModo(actual: _api.modo, alElegir: _cambiarModo),
          const BotonSalir(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _publicar,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Publicar producto', style: TextStyle(fontSize: 17)),
      ),
      body: SafeArea(
        // Se mide el alto que le queda al cuerpo con LayoutBuilder, no la
        // pantalla: así cuenta la barra de arriba, el teléfono acostado y la
        // letra grande. Con menos de 420 de alto la tarjeta de predicción y la
        // lista no caben juntas fijas, así que la tarjeta sube al desplazar.
        child: LayoutBuilder(
          builder: (context, espacio) {
            final prediccion = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Saludo(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: AccesoPrediccion(
                    // Le pasa su API para que Predicción use la misma.
                    alTocar: () => Navigator.of(
                      context,
                    ).pushNamed(DemandaScreen.ruta, arguments: _api),
                  ),
                ),
              ],
            );
            if (espacio.maxHeight < 420) {
              return NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverToBoxAdapter(child: prediccion),
                ],
                body: _lista(),
              );
            }
            return Column(
              children: [
                prediccion,
                Expanded(child: _lista()),
              ],
            );
          },
        ),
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
    return Center(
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
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 25,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Aún no publicas productos. Toca «Publicar producto» para que '
              'los compradores de Loja te vean.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 17,
                height: 1.4,
                color: Theme.of(context).colorScheme.secondary,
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
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1.5,
        ),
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
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Text(
                  producto.precioTexto,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: 17,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                Text(
                  disponibles > 0 ? 'Disponibles: $disponibles' : 'Agotado',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: 15,
                    color: Theme.of(context).colorScheme.secondary,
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

/// Bienvenida al productor con su nombre y el de su local.
class _Saludo extends StatelessWidget {
  const _Saludo();

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final usuario = ServicioCuentas.instancia.usuarioActual;
    final local = ServicioCuentas.instancia.perfilProductor;
    // Solo el primer nombre, para que quepa en una línea.
    final nombre = usuario?.nombre.trim().split(' ').first ?? '';
    final lineas = nombre.isEmpty ? ['Bienvenido'] : ['Bienvenido,', nombre];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final linea in lineas)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                linea,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'NotoSerif',
                  fontSize: 30,
                  height: 1.12,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
            ),
          if (local != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.storefront_rounded, size: 22, color: colores.secondary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${local.nombreLocal} · ${local.origen}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 17, color: colores.secondary),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
