import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/api_simulada.dart';
import '../data/carrito.dart';
import '../data/servicio_cuentas.dart';
import '../l10n/textos.dart';
import '../models/filtro_catalogo.dart';
import '../models/producto.dart';
import '../tema/tema_app.dart';
import '../widgets/productor/fondo_acuarela.dart';
import '../widgets/barra_liquida.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/catalogo/vista_catalogo.dart';
import '../widgets/pestana_categorias.dart';
import '../widgets/pestana_perfil.dart';
import 'carrito_screen.dart';
import 'configuracion_screen.dart';
import 'detalle_producto_screen.dart';
import 'editar_perfil_screen.dart';
import 'pedidos_screen.dart';
import 'perfil_productor_screen.dart';

/// Inicio del comprador: catálogo, categorías, pedidos y perfil, con la barra
/// de abajo. Al tocar un producto abre su detalle y, cuando se cierra, recibe
/// el producto actualizado y refresca la lista.
class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key, this.api});

  static const ruta = '/catalogo';

  /// Permite pasar otra API en las pruebas.
  final ApiSimulada? api;

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  static const _pestanaCatalogo = 0;
  static const _pestanaPedidos = 2;

  List<Seccion> get _secciones {
    final textos = context.textos;
    return [
      (icono: Icons.grid_view_rounded, texto: textos.seccionCatalogo),
      (
        icono: Icons.format_list_bulleted_rounded,
        texto: textos.seccionCategorias,
      ),
      (icono: Icons.receipt_long_outlined, texto: textos.seccionPedidos),
      (icono: Icons.person_outline_rounded, texto: textos.seccionPerfil),
    ];
  }

  late final ApiSimulada _api = widget.api ?? ApiSimulada();
  final _carrito = Carrito();

  // Filtro y favoritos avisan solo a quien los escucha, sin redibujar toda la
  // pantalla. Viven aquí porque los usan varias secciones.
  final _filtro = FiltroCatalogo();
  final _favoritos = ValueNotifier<Set<String>>({});

  int _pestana = _pestanaCatalogo;

  // Número con el que se pide el catálogo.
  static const _version = 0;

  @override
  void dispose() {
    _carrito.dispose();
    _filtro.dispose();
    _favoritos.dispose();
    super.dispose();
  }

  void _irA(int pestana) {
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    if (pestana == _pestana) return;
    setState(() => _pestana = pestana);
  }

  void _verFavoritos() {
    _filtro.verFavoritos();
    _irA(_pestanaCatalogo);
  }

  Future<void> _editarPerfil() async {
    final usuario = ServicioCuentas.instancia.usuarioActual;
    if (usuario == null) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditarPerfilScreen(usuario: usuario)),
    );
    if (!mounted || guardado != true) return;
    setState(() {}); // para mostrar los datos nuevos
    _avisar(context.textos.perfilActualizado);
  }

  void _configurar() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ConfiguracionScreen()),
    );
  }

  void _avisar(String mensaje) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(mensaje), duration: const Duration(seconds: 2)),
      );
  }

  void _agregar(Producto producto) {
    final agregado = _carrito.agregar(
      producto,
      disponibles: _api.disponibles(producto),
    );
    _avisar(
      agregado
          ? context.textos.enTuCarrito(producto.nombre)
          : context.textos.sinMasUnidades(producto.nombre),
    );
  }

  Future<void> _verCarrito() async {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final verPedidos = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CarritoScreen(carrito: _carrito, api: _api),
      ),
    );
    if (!mounted) return;
    // Se redibuja porque pueden haber cambiado las unidades disponibles.
    setState(() {
      if (verPedidos ?? false) _pestana = _pestanaPedidos;
    });
  }

  // Conserva el estado de las secciones al pasar de barra a riel.
  final _claveCuerpo = GlobalKey();

  // Evita abrir dos detalles con un doble toque.
  bool _abriendo = false;

  Future<void> _abrirDetalle(Producto producto) async {
    if (_abriendo) return;
    _abriendo = true;

    // Se quita el aviso anterior para que no tape los botones del detalle.
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    FocusManager.instance.primaryFocus?.unfocus();

    final actualizado = await Navigator.of(context).push<Producto>(
      MaterialPageRoute(
        builder: (_) => DetalleProductoScreen(producto: producto, api: _api),
      ),
    );
    _abriendo = false;

    // Después del await la pantalla pudo cerrarse, y el detalle pudo no devolver nada.
    if (!mounted) return;
    if (actualizado == null) return;

    final cambioFavorito = producto.esFavorito != actualizado.esFavorito;

    // Un conjunto nuevo avisa a la lista, que también actualiza lo disponible.
    final favoritos = {..._favoritos.value};
    if (actualizado.esFavorito) {
      favoritos.add(actualizado.id);
    } else {
      favoritos.remove(actualizado.id);
    }
    _favoritos.value = favoritos;

    // El mensaje se muestra aquí, en la pantalla que sigue viva (no en el detalle).
    if (cambioFavorito) {
      _avisar(
        actualizado.esFavorito
            ? context.textos.favoritoAgregado(actualizado.nombre)
            : context.textos.favoritoQuitado(actualizado.nombre),
      );
    }
  }

  /// Abre el perfil de un productor: su origen y lo que vende.
  void _abrirProductor(String nombre) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PerfilProductorScreen(
          nombre: nombre,
          api: _api,
          favoritos: _favoritos,
          alAbrir: _abrirDetalle,
          alAgregar: _agregar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Se mide el ancho de la ventana con MediaQuery.sizeOf, no el tipo de
    // equipo. Desde 600 (ventana mediana en Material) hay espacio para un riel
    // a un lado y se libera alto, que falta cuando el teléfono está acostado.
    final conRiel = MediaQuery.sizeOf(context).width >= 600;
    return PopScope(
      // El gesto atrás desde otra sección regresa primero al catálogo.
      canPop: _pestana == _pestanaCatalogo,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _irA(_pestanaCatalogo);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: estiloBarra(Theme.of(context).brightness),
        child: Scaffold(
          body: SafeArea(
            bottom: conRiel,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (conRiel)
                  RielCatalogo(
                    secciones: _secciones,
                    actual: _pestana,
                    alElegir: _irA,
                  ),
                Expanded(
                  key: const ValueKey('cuerpo'),
                  child: Stack(
                    key: _claveCuerpo,
                    fit: StackFit.expand,
                    children: [
                      // Paisaje con sol o luna detrás de las cuatro secciones.
                      // En el catálogo el astro va junto a la ubicación, porque
                      // arriba a la derecha están los botones. Acostado no hay
                      // alto para él.
                      if (MediaQuery.sizeOf(context).height >= 500)
                        FondoAcuarela(
                          astroArriba: _pestana == _pestanaCatalogo ? 56 : 28,
                          astroDerecha: _pestana == _pestanaCatalogo ? 130 : 26,
                        ),
                      // El catálogo se queda vivo para no volver a cargarlo.
                      Offstage(
                        offstage: _pestana != _pestanaCatalogo,
                        child: VistaCatalogo(
                          api: _api,
                          version: _version,
                          filtro: _filtro,
                          favoritos: _favoritos,
                          carrito: _carrito,
                          alVerFavoritos: _verFavoritos,
                          alVerCarrito: _verCarrito,
                          alAbrir: _abrirDetalle,
                          alAgregar: _agregar,
                          alAbrirProductor: _abrirProductor,
                        ),
                      ),
                      if (_pestana == 1)
                        PestanaCategorias(
                          alElegir: (categoria) {
                            _filtro.reiniciar(categoria);
                            _irA(_pestanaCatalogo);
                          },
                        ),
                      if (_pestana == _pestanaPedidos)
                        PedidosScreen(api: widget.api, enPestana: true),
                      if (_pestana == 3)
                        AnchoMaximo(
                          child: PestanaPerfil(
                            alVolver: () => _irA(_pestanaCatalogo),
                            alVerPedidos: () => _irA(_pestanaPedidos),
                            alVerFavoritos: _verFavoritos,
                            alConfigurar: _configurar,
                            alEditar: _editarPerfil,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: conRiel
              ? null
              : BarraLiquida(
                  secciones: _secciones,
                  actual: _pestana,
                  alElegir: _irA,
                ),
        ),
      ),
    );
  }
}
