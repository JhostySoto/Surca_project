import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/almacen_pagos.dart';
import '../data/carrito.dart';
import '../models/pedido.dart';
import '../widgets/amplio/carrito_amplio.dart';
import '../widgets/boton_grande.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/dialogo_pedido.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/silueta_cesta.dart';
import '../widgets/ancho_maximo.dart';
import 'pedido_enviado_screen.dart';
import '../l10n/traductor.dart';

/// Lo que se ve cuando no hay nada: la silueta de una cesta.
class _CarritoVacio extends StatelessWidget {
  const _CarritoVacio();

  @override
  Widget build(BuildContext context) {
    // Se mide el espacio libre. Si es ancho y bajo (teléfono acostado) la cesta
    // va a un lado y el texto con el botón al otro, así nada queda cortado.
    return LayoutBuilder(
      builder: (context, espacio) {
        final acostado = espacio.maxWidth >= 600 && espacio.maxHeight < 500;
        final texto = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Carrito vacío'.tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 20),
            const _BotonIrAlCatalogo(),
          ],
        );
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: acostado
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SiluetaCesta(ancho: 130),
                      const SizedBox(width: 48),
                      texto,
                    ],
                  )
                : Column(
                    children: [
                      const SiluetaCesta(ancho: 170),
                      const SizedBox(height: 20),
                      texto,
                    ],
                  ),
          ),
        );
      },
    );
  }
}

/// Lleva de vuelta al catálogo, que está justo detrás del carrito.
class _BotonIrAlCatalogo extends StatelessWidget {
  const _BotonIrAlCatalogo();

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      key: const Key('ir_al_catalogo'),
      onPressed: () => Navigator.of(context).pop(false),
      style: FilledButton.styleFrom(minimumSize: const Size(220, 56)),
      icon: const Icon(Icons.storefront_rounded),
      label: Text('Ir al catálogo'.tr),
    );
  }
}

/// Carrito: se revisan las cantidades y se envía todo. Cada producto queda como
/// un pedido. Después de enviar se cierra devolviendo true si la persona quiere
/// ver sus pedidos y false si quiere seguir comprando.
class CarritoScreen extends StatefulWidget {
  const CarritoScreen({
    super.key,
    required this.carrito,
    required this.api,
    this.barra,
  });

  /// Solo en computadora: la barra de arriba. Recibe cómo salir del carrito
  /// antes de ir a otra parte.
  final Widget Function(void Function(VoidCallback destino) salir)? barra;

  final Carrito carrito;
  final ApiSimulada api;

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  bool _enviando = false;

  Future<void> _pedir() async {
    if (_enviando) return;
    final carrito = widget.carrito;
    final lineas = carrito.lineas;
    final grupos = _porProductor();
    final productores = grupos.length;
    final pago = await confirmarPedido(
      context,
      articulos: [
        for (final linea in lineas)
          (
            cantidad: linea.cantidad,
            nombre: linea.producto.nombre,
            detalle: linea.producto.categoria.etiqueta,
            centavos: linea.totalCentavos,
          ),
      ],
      totalCentavos: carrito.totalCentavos,
      avisos: [
        if (productores > 1)
          'Tu compra es a {0} productores. Cada uno confirma su parte.'.trCon([
            productores,
          ]),
      ],
      partes: [
        for (final MapEntry(key: productor, value: suyas) in grupos.entries)
          (
            productor: productor,
            centavos: suyas.fold(0, (suma, l) => suma + l.totalCentavos),
          ),
      ],
    );
    if (pago == null || !mounted) return;
    setState(() => _enviando = true);
    // Todos los productos se envían a la vez: la espera es la de uno solo, no
    // la suma de todos.
    final resultados = await Future.wait([
      for (final linea in lineas) _enviar(linea),
    ]);
    // Lo que se envió sale del carrito; lo que falló se queda para reintentar.
    final enviados = <Pedido>[];
    String? error;
    for (var i = 0; i < lineas.length; i++) {
      final (:pedido, :fallo) = resultados[i];
      if (pedido != null) {
        enviados.add(pedido);
        AlmacenPagos.instancia.registrarElegido(
          pedido.id,
          lineas[i].producto.productor,
          pago,
        );
        carrito.quitar(lineas[i].producto.id);
      } else {
        error ??= fallo;
      }
    }
    if (!mounted) return;
    if (error != null) {
      setState(() => _enviando = false);
      mostrarError(context, error);
      return;
    }
    final navegador = Navigator.of(context);
    final verPedidos = await navegador.push<bool>(
      MaterialPageRoute(builder: (_) => PedidoEnviadoScreen(pedidos: enviados)),
    );
    if (mounted) navegador.pop(verPedidos ?? false);
  }

  /// Envía un producto y devuelve el pedido o la razón por la que falló.
  Future<({Pedido? pedido, String? fallo})> _enviar(LineaCarrito linea) async {
    try {
      final pedido = await widget.api.crearPedido(
        producto: linea.producto,
        cantidad: linea.cantidad,
        claveIdempotencia: linea.clave,
      );
      return (pedido: pedido, fallo: null);
    } on ApiException catch (e) {
      return (pedido: null, fallo: e.mensaje);
    }
  }

  /// Las líneas juntas por productor, en el orden en que entraron al carrito.
  Map<String, List<LineaCarrito>> _porProductor() {
    final grupos = <String, List<LineaCarrito>>{};
    for (final linea in widget.carrito.lineas) {
      grupos.putIfAbsent(linea.producto.productor, () => []).add(linea);
    }
    return grupos;
  }

  /// Aviso (si hay varios productores) y un bloque por cada uno: su nombre, sus
  /// productos y su subtotal.
  List<Widget> _bloques() {
    final grupos = _porProductor();
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return [
      if (grupos.length > 1)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            'Tu compra es a {0} productores. Cada uno confirma su parte.'.trCon(
              [grupos.length],
            ),
            textAlign: TextAlign.center,
            style: tema.bodyMedium!.copyWith(
              fontSize: 15,
              color: colores.secondary,
            ),
          ),
        ),
      for (final MapEntry(key: productor, value: lineas) in grupos.entries) ...[
        Row(
          children: [
            Icon(Icons.storefront_rounded, size: 20, color: colores.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                productor,
                style: tema.titleMedium!.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final linea in lineas) ...[
          _linea(linea),
          const SizedBox(height: 8),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Subtotal: {0}'.trCon([
              dinero(
                lineas.fold(
                  0,
                  (s, l) => s + l.producto.precioCentavos * l.cantidad,
                ),
              ),
            ]),
            style: tema.bodyLarge!.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colores.secondary,
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    ];
  }

  /// Cierra el carrito y va a [destino]. Mientras se envía no se sale.
  void _salir(VoidCallback destino) {
    if (_enviando) return;
    Navigator.of(context).pop(false);
    destino();
  }

  Widget _amplio() => Scaffold(
    // Sin la barra del catálogo, queda la flecha para volver.
    appBar: widget.barra == null ? AppBar(title: Text('Mi carrito'.tr)) : null,
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?widget.barra?.call(_salir),
          Expanded(
            child: ListenableBuilder(
              listenable: widget.carrito,
              builder: (context, _) => widget.carrito.vacio
                  ? const _CarritoVacio()
                  : CarritoAmplio(
                      carrito: widget.carrito,
                      disponibles: (l) => widget.api.disponibles(l.producto),
                      enviando: _enviando,
                      alPedir: _pedir,
                    ),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final carrito = widget.carrito;
    return PopScope(
      // Mientras se envía no se puede salir.
      canPop: !_enviando,
      child: RielCatalogo.deComputadora(context)
          ? _amplio()
          : Scaffold(
              appBar: AppBar(title: Text('Mi carrito'.tr)),
              body: Centrado(
                ancho: 640,
                child: SafeArea(
                  child: ListenableBuilder(
                    listenable: carrito,
                    builder: (context, _) => carrito.vacio
                        ? const _CarritoVacio()
                        : LayoutBuilder(
                            builder: (context, medidas) {
                              // Acostado (poco alto) el resumen fijo abajo tapaba la
                              // lista y se desbordaba: ahí todo se desplaza junto.
                              if (medidas.maxHeight < 450) {
                                return ListView(
                                  padding: const EdgeInsets.all(16),
                                  children: [..._bloques(), _resumen()],
                                );
                              }
                              return Column(
                                children: [
                                  Expanded(
                                    child: ListView(
                                      padding: const EdgeInsets.all(16),
                                      children: _bloques(),
                                    ),
                                  ),
                                  _resumen(),
                                ],
                              );
                            },
                          ),
                  ),
                ),
              ),
            ),
    );
  }

  /// Panel de abajo con el total y el botón para pedir.
  Widget _resumen() {
    final carrito = widget.carrito;
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: colores.outlineVariant, width: 1.5),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Productos: {0}'.trCon([carrito.lineas.length]),
            style: tema.bodyLarge!.copyWith(
              fontSize: 17,
              color: colores.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Total: {0}'.trCon([dinero(carrito.totalCentavos)]),
            style: tema.headlineSmall!.copyWith(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
          const SizedBox(height: 14),
          if (_enviando)
            const SizedBox(
              height: 64,
              child: Center(child: CircularProgressIndicator()),
            )
          else
            BotonGrande(texto: 'Hacer pedido'.tr, onPressed: _pedir),
        ],
      ),
    );
  }

  Widget _linea(LineaCarrito linea) {
    final producto = linea.producto;
    final quedan = widget.api.disponibles(producto);
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 4, 12),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Row(
        children: [
          ImagenProducto(
            ruta: producto.imagen,
            nombre: producto.nombre,
            ancho: 54,
            alto: 54,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre.tr,
                  style: tema.titleMedium!.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: colores.primary,
                  ),
                ),
                Text(
                  '${dinero(producto.precioCentavos)} · ${producto.unidad.tr}',
                  style: tema.bodyMedium!.copyWith(
                    fontSize: 14,
                    color: colores.secondary,
                  ),
                ),
              ],
            ),
          ),
          _boton(
            'Quitar uno de {0}'.trCon([producto.nombre]),
            Icons.remove_circle_outline_rounded,
            _enviando || linea.cantidad <= 1
                ? null
                : () => widget.carrito.restar(producto.id),
          ),
          // Ancho mínimo y no fijo: con la letra al 200 % un "12" ya no se
          // parte en "1" y "2"; el nombre del producto cede el espacio.
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 22),
            child: Text(
              '${linea.cantidad}',
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              style: tema.titleMedium!.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _boton(
            'Sumar uno de {0}'.trCon([producto.nombre]),
            Icons.add_circle_outline_rounded,
            _enviando || linea.cantidad >= quedan
                ? null
                : () => widget.carrito.agregar(producto, disponibles: quedan),
          ),
          _boton(
            'Eliminar {0}'.trCon([producto.nombre]),
            Icons.delete_outline_rounded,
            _enviando ? null : () => widget.carrito.quitar(producto.id),
            color: colores.secondary,
          ),
        ],
      ),
    );
  }

  Widget _boton(
    String ayuda,
    IconData icono,
    VoidCallback? alPulsar, {
    Color? color,
  }) {
    return IconButton(
      tooltip: ayuda,
      onPressed: alPulsar,
      color: color,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 44),
      style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      icon: Icon(icono),
    );
  }
}
