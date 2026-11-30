import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/api_simulada.dart';
import '../data/carrito.dart';
import '../data/servicio_cuentas.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';
import '../widgets/barra_liquida.dart';
import '../widgets/carga_datos.dart';
import '../widgets/icono_alimento.dart';
import '../widgets/pestana_categorias.dart';
import '../widgets/pestana_perfil.dart';
import '../widgets/tarjeta_producto.dart';
import 'carrito_screen.dart';
import 'configuracion_screen.dart';
import 'detalle_producto_screen.dart';
import 'editar_perfil_screen.dart';
import 'pedidos_screen.dart';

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

  static const _secciones = <Seccion>[
    (icono: Icons.grid_view_rounded, texto: 'Catálogo'),
    (icono: Icons.format_list_bulleted_rounded, texto: 'Categorías'),
    (icono: Icons.receipt_long_outlined, texto: 'Pedidos'),
    (icono: Icons.person_outline_rounded, texto: 'Perfil'),
  ];

  late final ApiSimulada _api = widget.api ?? ApiSimulada();
  final _carrito = Carrito();
  final _busqueda = TextEditingController();

  // Los favoritos viven aquí: es la pantalla que se queda viva al volver.
  final Set<String> _favoritos = {};

  int _pestana = _pestanaCatalogo;

  /// Categoría elegida; null muestra todas.
  Categoria? _categoria;

  /// Muestra solo los productos marcados con el corazón.
  bool _soloFavoritos = false;

  // Al cambiar este número se vuelve a pedir el catálogo.
  int _version = 0;

  @override
  void dispose() {
    _carrito.dispose();
    _busqueda.dispose();
    super.dispose();
  }

  void _cambiarModo(ModoSimulado modo) {
    setState(() {
      _api.modo = modo;
      _version++;
      _pestana = _pestanaCatalogo;
    });
  }

  void _irA(int pestana) {
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    setState(() => _pestana = pestana);
  }

  void _verFavoritos() {
    _soloFavoritos = true;
    _categoria = null;
    _busqueda.clear();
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
    _avisar('Perfil actualizado');
  }

  void _configurar() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (pantalla) => ConfiguracionScreen(
          modo: _api.modo,
          alElegirModo: (modo) {
            Navigator.of(pantalla).pop();
            _cambiarModo(modo);
          },
        ),
      ),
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
          ? '${producto.nombre} en tu carrito'
          : 'No quedan más unidades de ${producto.nombre}',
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

  // Evita abrir dos detalles con un doble toque.
  bool _abriendo = false;

  Future<void> _abrirDetalle(Producto producto) async {
    if (_abriendo) return;
    _abriendo = true;

    // Se quita el aviso anterior para que no tape los botones del detalle.
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    FocusScope.of(context).unfocus();

    final actualizado = await Navigator.of(context).push<Producto>(
      MaterialPageRoute(
        builder: (_) => DetalleProductoScreen(producto: producto),
      ),
    );
    _abriendo = false;

    // Después del await la pantalla pudo cerrarse, y el detalle pudo no devolver nada.
    if (!mounted) return;
    if (actualizado == null) return;

    final cambioFavorito = producto.esFavorito != actualizado.esFavorito;

    setState(() {
      if (actualizado.esFavorito) {
        _favoritos.add(actualizado.id);
      } else {
        _favoritos.remove(actualizado.id);
      }
    });

    // El mensaje se muestra aquí, en la pantalla que sigue viva (no en el detalle).
    if (cambioFavorito) {
      _avisar(
        actualizado.esFavorito
            ? '${actualizado.nombre} agregado a tus favoritos'
            : '${actualizado.nombre} quitado de tus favoritos',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // El gesto atrás desde otra sección regresa primero al catálogo.
      canPop: _pestana == _pestanaCatalogo,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _irA(_pestanaCatalogo);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // El catálogo se queda vivo para no volver a cargarlo.
                Offstage(
                  offstage: _pestana != _pestanaCatalogo,
                  child: _catalogo(),
                ),
                if (_pestana == 1)
                  PestanaCategorias(
                    alElegir: (categoria) {
                      _categoria = categoria;
                      _soloFavoritos = false;
                      _busqueda.clear();
                      _irA(_pestanaCatalogo);
                    },
                  ),
                if (_pestana == _pestanaPedidos)
                  PedidosScreen(api: widget.api, enPestana: true),
                if (_pestana == 3)
                  PestanaPerfil(
                    alVolver: () => _irA(_pestanaCatalogo),
                    alVerPedidos: () => _irA(_pestanaPedidos),
                    alVerFavoritos: _verFavoritos,
                    alConfigurar: _configurar,
                    alEditar: _editarPerfil,
                  ),
              ],
            ),
          ),
          bottomNavigationBar: BarraLiquida(
            secciones: _secciones,
            actual: _pestana,
            alElegir: _irA,
          ),
        ),
      ),
    );
  }

  Widget _catalogo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fresco de Loja',
                      style: TextStyle(fontSize: 17, color: SurcaColors.marron),
                    ),
                    TituloPestana('Catálogo'),
                  ],
                ),
              ),
              IconButton(
                tooltip: _soloFavoritos ? 'Ver todos' : 'Mis favoritos',
                iconSize: 30,
                color: SurcaColors.marron,
                onPressed: _soloFavoritos
                    ? () => setState(() => _soloFavoritos = false)
                    : _verFavoritos,
                icon: Icon(
                  _soloFavoritos
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                ),
              ),
              ListenableBuilder(
                listenable: _carrito,
                builder: (context, _) => IconButton(
                  tooltip: 'Mi carrito',
                  iconSize: 30,
                  color: SurcaColors.marron,
                  onPressed: _verCarrito,
                  icon: Badge(
                    isLabelVisible: !_carrito.vacio,
                    label: Text('${_carrito.unidades}'),
                    backgroundColor: SurcaColors.verdeOscuro,
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: TextField(
            key: const Key('campo_busqueda'),
            controller: _busqueda,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Buscar papa, queso, frutas…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _busqueda.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Borrar búsqueda',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(_busqueda.clear),
                    ),
              filled: true,
              fillColor: SurcaColors.blanco,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: CargaDatos<List<Producto>>(
            key: ValueKey(_version),
            cargar: _api.obtenerProductos,
            estaVacio: (productos) => productos.isEmpty,
            textoCarga: 'Cargando el catálogo…',
            tituloVacio: 'No hay productos todavía',
            textoVacio: 'Vuelve pronto: los productores están publicando.',
            conDatos: (context, productos) => _lista(productos),
          ),
        ),
      ],
    );
  }

  Widget _lista(List<Producto> productos) {
    final texto = _sinTildes(_busqueda.text.trim());
    final visibles = [
      for (final p in productos)
        if ((_categoria == null || p.categoria == _categoria) &&
            (!_soloFavoritos || _favoritos.contains(p.id)) &&
            _sinTildes('${p.nombre} ${p.categoria.etiqueta}').contains(texto))
          p,
    ];
    // Solo se ofrecen las categorías que tienen productos, más la elegida.
    final categorias = [
      for (final c in Categoria.values)
        if (c == _categoria || productos.any((p) => p.categoria == c)) c,
    ];
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                _filtro(Alimento.carrito, 'Todos', null),
                if (_soloFavoritos)
                  _pastilla(null, 'Favoritos', elegido: true, alElegir: () {}),
                for (final c in categorias)
                  _filtro(iconoCategoria(c), c.etiqueta, c),
              ],
            ),
          ),
        ),
        Expanded(
          child: visibles.isEmpty ? _sinResultados() : _cuadricula(visibles),
        ),
      ],
    );
  }

  /// Dos columnas en el teléfono; más si la pantalla es ancha.
  Widget _cuadricula(List<Producto> productos) {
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
              esFavorito: _favoritos.contains(base.id),
            );
            return TarjetaProducto(
              producto: producto,
              onTap: () => _abrirDetalle(producto),
              alAgregar: _api.disponibles(producto) > 0
                  ? () => _agregar(producto)
                  : null,
            );
          },
        );
      },
    );
  }

  Widget _filtro(Alimento icono, String texto, Categoria? categoria) {
    return _pastilla(
      icono,
      texto,
      elegido: !_soloFavoritos && _categoria == categoria,
      alElegir: () => setState(() {
        _categoria = categoria;
        _soloFavoritos = false;
      }),
    );
  }

  Widget _pastilla(
    // Sin ícono de alimento es la pastilla de favoritos.
    Alimento? icono,
    String texto, {
    required bool elegido,
    required VoidCallback alElegir,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: FittedBox(
          child: icono == null
              ? Icon(
                  Icons.favorite_rounded,
                  color: elegido ? SurcaColors.crema : SurcaColors.marron,
                )
              : IconoAlimento(
                  icono,
                  color: elegido ? SurcaColors.crema : SurcaColors.verdeOscuro,
                ),
        ),
        label: Text(texto),
        selected: elegido,
        showCheckmark: false,
        onSelected: (_) => alElegir(),
        backgroundColor: SurcaColors.crema,
        selectedColor: SurcaColors.verdeOscuro,
        labelStyle: TextStyle(
          fontSize: 15,
          color: elegido ? SurcaColors.crema : const Color(0xFF1B1B18),
        ),
        shape: const StadiumBorder(),
        side: BorderSide(
          color: elegido ? SurcaColors.verdeOscuro : SurcaColors.borde,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _sinResultados() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 56,
              color: SurcaColors.verdeSuave,
            ),
            const SizedBox(height: 12),
            Text(
              _soloFavoritos && _favoritos.isEmpty
                  ? 'Aún no tienes favoritos.\nAbre un producto y toca el corazón.'
                  : 'No encontramos productos',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, color: SurcaColors.marron),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => setState(() {
                _busqueda.clear();
                _categoria = null;
                _soloFavoritos = false;
              }),
              child: const Text('Ver todos', style: TextStyle(fontSize: 17)),
            ),
          ],
        ),
      ),
    );
  }

  /// Para que "platano" encuentre "Plátano".
  static String _sinTildes(String texto) {
    const cambios = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
    };
    return texto.toLowerCase().split('').map((c) => cambios[c] ?? c).join();
  }
}
