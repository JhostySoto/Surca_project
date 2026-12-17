import 'package:flutter/material.dart';

import '../aviso_flotante.dart';

import '../../data/api_simulada.dart';
import '../../data/servicio_cuentas.dart';
import '../../models/filtro_catalogo.dart';
import '../../models/producto.dart';
import '../../tema/tema_app.dart';
import '../carga_datos.dart';
import '../amplio/comunes.dart';
import '../catalogo/campo_busqueda.dart';
import '../catalogo/riel_catalogo.dart';
import '../catalogo/sin_resultados.dart';
import '../ilustracion_cultivo.dart';
import 'fondo_acuarela.dart';
import 'hoja_editar_producto.dart';
import 'tarjeta_producto_propio.dart';
import '../../l10n/textos.dart';
import '../../l10n/traductor.dart';

/// La sección Catálogo del productor: saludo, buscador y sus productos en
/// cuadrícula, con lápiz para editar y tres puntos para eliminar.
class PestanaCatalogoProductor extends StatelessWidget {
  const PestanaCatalogoProductor({
    super.key,
    required this.api,
    required this.version,
    required this.filtro,
    required this.alCambiar,
    required this.alPublicar,
  });

  final VoidCallback alPublicar;

  final ApiSimulada api;

  /// Al cambiar este número se vuelve a pedir la lista.
  final int version;
  final FiltroCatalogo filtro;

  /// Avisa que algo cambió en los productos, con el mensaje para la persona.
  final ValueChanged<String> alCambiar;

  Future<void> _editar(BuildContext context, Producto producto) async {
    final textos = context.textos;
    final guardado = await editarProducto(
      context,
      producto: producto,
      api: api,
    );
    if (guardado != null) {
      alCambiar(textos.productoActualizado(guardado.nombre));
    }
  }

  Future<void> _eliminar(BuildContext context, Producto producto) async {
    final textos = context.textos;
    final quiere = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text(textos.eliminarPregunta(producto.nombre)),
        content: Text(textos.eliminarExplicacion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(false),
            child: Text(textos.cancelar),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogo).pop(true),
            child: Text(textos.eliminar),
          ),
        ],
      ),
    );
    if (quiere != true || !context.mounted) return;
    try {
      await api.eliminarProducto(producto.id);
      alCambiar(textos.productoEliminado(producto.nombre));
    } on ApiException catch (e) {
      if (!context.mounted) return;
      mostrarAvisoFlotante(context, e.mensaje, tipo: TipoAviso.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Se mide el alto que le queda a la sección con LayoutBuilder, no la
    // pantalla: así cuenta el teléfono acostado y la letra grande. Con menos de
    // 420 de alto el encabezado no cabe fijo junto a la lista y se desplaza.
    final amplio = RielCatalogo.deComputadora(context);
    return LayoutBuilder(
      builder: (context, espacio) {
        final encabezado = amplio
            ? _EncabezadoAmplio(filtro: filtro, alPublicar: alPublicar)
            : _Encabezado(filtro: filtro);
        final lista = CargaDatos<List<Producto>>(
          key: ValueKey(version),
          cargar: api.obtenerMisProductos,
          estaVacio: (productos) => productos.isEmpty,
          textoCarga: context.textos.cargandoMisProductos,
          tituloVacio: context.textos.misProductosVacioTitulo,
          textoVacio: context.textos.misProductosVacioTexto,
          vacio: (context) => amplio
              ? Container(
                  margin: const EdgeInsets.fromLTRB(28, 16, 28, 28),
                  decoration: cajaAmplia(context),
                  child: _CatalogoVacio(alPublicar: alPublicar),
                )
              : const _CatalogoVacio(),
          conDatos: (context, productos) => ListenableBuilder(
            listenable: filtro,
            builder: (context, _) {
              final visibles = filtro.aplicar(productos, const {});
              if (visibles.isEmpty) {
                return SinResultados(
                  mensaje: context.textos.noEncontramosProductos,
                  alVerTodos: filtro.reiniciar,
                );
              }
              return _Cuadricula(
                productos: visibles,
                api: api,
                alEditar: (p) => _editar(context, p),
                alEliminar: (p) => _eliminar(context, p),
              );
            },
          ),
        );
        if (espacio.maxHeight < 420) {
          return NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverToBoxAdapter(child: encabezado),
            ],
            body: lista,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            encabezado,
            Expanded(child: lista),
          ],
        );
      },
    );
  }
}

/// Barra de arriba, saludo y buscador, sobre las lomas del paisaje.
class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.filtro});

  final FiltroCatalogo filtro;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    // El paisaje del fondo lo pone la pantalla de afuera (FondoAcuarela), que
    // mide FondoAcuarela.alto. El buscador queda justo en la línea donde
    // termina: la mitad sobre el paisaje y la mitad sobre el crema.
    const mitadBuscador = 26.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: FondoAcuarela.alto - mitadBuscador,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Text(
                  context.textos.miCatalogo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 30,
                    height: 1.12,
                    fontWeight: FontWeight.w700,
                    color: colores.primary,
                  ),
                ),
              ),
              const _Saludo(),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: CampoBusqueda(
                controlador: filtro.busqueda,
                sugerencia: context.textos.buscarEnMiCatalogo,
                margen: const EdgeInsets.only(left: 24),
              ),
            ),
            const SizedBox(width: 10),
            _BotonFiltro(filtro: filtro),
            const SizedBox(width: 24),
          ],
        ),
      ],
    );
  }
}

/// En computadora: título y saludo a la izquierda; filtro y publicar a la
/// derecha. El buscador está en la barra de arriba.
class _EncabezadoAmplio extends StatelessWidget {
  const _EncabezadoAmplio({required this.filtro, required this.alPublicar});

  final FiltroCatalogo filtro;
  final VoidCallback alPublicar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: FondoAcuarela.alto),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 24, 0),
                  child: Text(
                    context.textos.miCatalogo,
                    style: TextStyle(
                      fontFamily: 'NotoSerif',
                      fontSize: 32,
                      height: 1.12,
                      fontWeight: FontWeight.w700,
                      color: colores.primary,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: _Saludo(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 28, right: 28),
            child: Row(
              children: [
                _BotonFiltro(filtro: filtro),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: alPublicar,
                  style: _estiloPublicar,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.textos.publicarProducto),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final _estiloPublicar = FilledButton.styleFrom(
  minimumSize: const Size(0, 52),
  padding: const EdgeInsets.symmetric(horizontal: 24),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  textStyle: const TextStyle(
    fontFamily: 'Poppins',
    fontSize: 16,
    fontWeight: FontWeight.w700,
  ),
);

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
    final lineas = nombre.isEmpty
        ? [context.textos.saludoProductor]
        : [context.textos.saludoProductorNombre(nombre)];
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
                  fontSize: 21,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: colores.primary,
                ),
              ),
            ),
          if (local != null) ...[
            const SizedBox(height: 6),
            _LineaLocal(
              icono: Icons.storefront_rounded,
              texto: local.nombreLocal,
            ),
            const SizedBox(height: 2),
            _LineaLocal(icono: Icons.location_on_outlined, texto: local.origen),
          ],
        ],
      ),
    );
  }
}

/// Una línea del encabezado con su icono, que se corta con puntos si es larga.
class _LineaLocal extends StatelessWidget {
  const _LineaLocal({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.secondary;
    return Row(
      children: [
        Icon(icono, size: 20, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 16, color: color),
          ),
        ),
      ],
    );
  }
}

/// Botón junto al buscador: elige la categoría que se muestra.
class _BotonFiltro extends StatelessWidget {
  const _BotonFiltro({required this.filtro});

  final FiltroCatalogo filtro;

  void _abrir(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (hoja) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: ListenableBuilder(
            listenable: filtro,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.textos.verPorCategoria,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(context.textos.filtroTodas),
                      selected: filtro.categoria == null,
                      onSelected: (_) {
                        filtro.elegirCategoria(null);
                        Navigator.of(hoja).pop();
                      },
                    ),
                    for (final c in Categoria.ofrecidas)
                      ChoiceChip(
                        label: Text(context.textos.categoria(c)),
                        selected: filtro.categoria == c,
                        onSelected: (_) {
                          filtro.elegirCategoria(c);
                          Navigator.of(hoja).pop();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: filtro,
      builder: (context, _) => Tooltip(
        message: context.textos.filtrarPorCategoria,
        child: Material(
          color: colores.brightness == Brightness.light
              ? ColoresMarca.blanco
              : colores.surfaceContainerLow,
          elevation: 3,
          shadowColor: ColoresMarca.sombraSuave,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colores.outlineVariant, width: 1.2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _abrir(context),
            child: SizedBox(
              width: 52,
              height: 52,
              child: Badge(
                isLabelVisible: filtro.categoria != null,
                smallSize: 10,
                backgroundColor: colores.primary,
                alignment: Alignment.topRight,
                offset: const Offset(-10, 10),
                child: Icon(Icons.tune_rounded, color: colores.secondary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Los productos en dos columnas (más si la pantalla es ancha).
class _Cuadricula extends StatelessWidget {
  const _Cuadricula({
    required this.productos,
    required this.api,
    required this.alEditar,
    required this.alEliminar,
  });

  final List<Producto> productos;
  final ApiSimulada api;
  final ValueChanged<Producto> alEditar;
  final ValueChanged<Producto> alEliminar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, espacio) {
        const margen = 20.0;
        const hueco = 12.0;
        final ancho = espacio.maxWidth - margen * 2;
        final columnas = (ancho / 190).ceil().clamp(2, 6);
        final anchoTarjeta = (ancho - hueco * (columnas - 1)) / columnas;
        final escala = MediaQuery.textScalerOf(context);
        // Cada presentación suma dos líneas de texto: precio y existencias.
        final lineas = productos
            .map((p) => p.opciones.length)
            .fold(1, (mayor, n) => n > mayor ? n : mayor);
        final alto = anchoTarjeta * 0.78 + escala.scale(50 + 46.0 * lineas);
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(margen + 4, 10, margen, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.textos.misProductos,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      context.textos.numeroProductos(productos.length),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              // El espacio de abajo evita que el botón tape el último producto.
              padding: const EdgeInsets.fromLTRB(margen, 0, margen, 100),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columnas,
                  mainAxisSpacing: hueco,
                  crossAxisSpacing: hueco,
                  mainAxisExtent: alto,
                ),
                delegate: SliverChildBuilderDelegate((context, i) {
                  final producto = productos[i];
                  return TarjetaProductoPropio(
                    producto: producto,
                    disponibles: {
                      for (final opcion in producto.opciones)
                        opcion: api.disponibles(opcion),
                    },
                    alEditar: () => alEditar(producto),
                    alEliminar: () => alEliminar(producto),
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

/// Invitación a publicar el primer producto.
class _CatalogoVacio extends StatelessWidget {
  const _CatalogoVacio({this.alPublicar});

  /// En computadora la tarjeta trae su propio botón.
  final VoidCallback? alPublicar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        // El espacio de abajo evita que el botón tape el texto.
        padding: EdgeInsets.fromLTRB(32, 20, 32, alPublicar == null ? 100 : 20),
        child: Column(
          children: [
            const IlustracionCultivo(),
            const SizedBox(height: 18),
            Text(
              context.textos.listoParaCrecerTitulo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 25,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: colores.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.textos.listoParaCrecerTexto,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 17,
                height: 1.4,
                color: colores.secondary,
              ),
            ),
            if (alPublicar != null) ...[
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: alPublicar,
                style: _estiloPublicar,
                icon: const Icon(Icons.add_rounded),
                label: Text('Publicar tu primer producto'.tr),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
