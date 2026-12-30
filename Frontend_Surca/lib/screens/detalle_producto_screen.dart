import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/carrito.dart' show dinero;
import '../data/almacen_pagos.dart';
import '../data/claves.dart';
import '../models/pedido.dart';
import '../models/producto.dart';
import '../widgets/boton_grande.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/detalle/detalle_amplio.dart';
import '../widgets/dialogo_pedido.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/hoja_compartir.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/ancho_maximo.dart';
import 'pedido_enviado_screen.dart';
import 'pedidos_screen.dart';
import '../l10n/traductor.dart';

/// Detalle de un producto: se elige la cantidad y se hace el pedido. Al salir
/// (flecha del AppBar o gesto atrás), devuelve el producto con los cambios.
class DetalleProductoScreen extends StatefulWidget {
  const DetalleProductoScreen({
    super.key,
    required this.producto,
    required this.api,
    this.alAgregarCarrito,
    this.barra,
    this.alPedirCuenta,
  });

  /// Solo para visitantes: invita a entrar en vez de pedir o guardar.
  final VoidCallback? alPedirCuenta;

  final Producto producto;

  /// La API llega desde afuera (la misma del catálogo, o una falsa en las
  /// pruebas). La pantalla no crea su propio servicio.
  final ApiSimulada api;

  /// Solo en computadora: agrega al carrito lo elegido.
  final void Function(Producto opcion, int cantidad)? alAgregarCarrito;

  /// Solo en computadora: la barra de arriba. Recibe cómo salir del detalle
  /// antes de ir a otra parte.
  final Widget Function(void Function(VoidCallback destino) salir)? barra;

  @override
  State<DetalleProductoScreen> createState() => _DetalleProductoScreenState();
}

class _DetalleProductoScreenState extends State<DetalleProductoScreen> {
  ApiSimulada get _api => widget.api;

  // El estado que cambia vive aquí, en el widget más bajo que lo necesita.
  late Producto _producto;

  /// Cómo se va a pedir: por libra, por unidad…
  late Producto _opcion;
  int _cantidad = 1;
  bool _enviando = false;

  /// Identifica ESTE pedido. Si hay que reintentar se manda la misma clave,
  /// para que no se guarde dos veces. Cambia cuando el pedido ya se envió.
  String _clave = nuevaClave();

  @override
  void initState() {
    super.initState();
    _producto = widget.producto;
    // Se abre con el mismo precio que mostraba la tarjeta.
    _opcion = _producto.opciones.firstWhere((o) => o.id == _producto.id);
  }

  void _alternarFavorito() {
    final pedirCuenta = widget.alPedirCuenta;
    if (pedirCuenta != null) return pedirCuenta();
    setState(
      () => _producto = _producto.copyWith(esFavorito: !_producto.esFavorito),
    );
  }

  void _cambiarCantidad(int cambio) {
    setState(() {
      _cantidad += cambio;
      _clave = nuevaClave(); // otra cantidad es otro pedido
    });
  }

  void _elegirOpcion(Producto opcion) {
    if (opcion.id == _opcion.id || _enviando) return;
    setState(() {
      _opcion = opcion;
      _cantidad = 1;
      _clave = nuevaClave();
    });
  }

  void _compartir() => mostrarHojaCompartir(
    context,
    'Mira {0} en Surca: {1}. (Datos de demostración)'.trCon([
      _producto.nombre.tr,
      _opcion.precioTexto,
    ]),
  );

  Future<PagoElegido?> _confirmar() => confirmarPedido(
    context,
    articulos: [
      (
        cantidad: _cantidad,
        nombre: _opcion.nombre,
        detalle: '${_opcion.categoria.etiqueta} · ${_opcion.unidad.tr}',
        centavos: _opcion.precioCentavos * _cantidad,
      ),
    ],
    totalCentavos: _opcion.precioCentavos * _cantidad,
    partes: [
      (
        productor: _opcion.productor,
        centavos: _opcion.precioCentavos * _cantidad,
      ),
    ],
  );

  Future<void> _hacerPedido() async {
    if (_enviando) return;
    final pedirCuenta = widget.alPedirCuenta;
    if (pedirCuenta != null) return pedirCuenta();
    final pago = await _confirmar();
    if (pago == null || !mounted) return;
    setState(() => _enviando = true);

    final Pedido pedido;
    try {
      pedido = await _api.crearPedido(
        producto: _opcion,
        cantidad: _cantidad,
        claveIdempotencia: _clave,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _enviando = false);
      mostrarError(context, e.mensaje);
      return;
    }
    AlmacenPagos.instancia.registrarElegido(pedido.id, _opcion.productor, pago);
    if (!mounted) return;
    setState(() {
      _enviando = false;
      _cantidad = 1;
      _clave = nuevaClave();
    });

    final navegador = Navigator.of(context);
    final verPedidos = await navegador.push<bool>(
      MaterialPageRoute(builder: (_) => PedidoEnviadoScreen(pedidos: [pedido])),
    );
    if (!mounted) return;
    // Se vuelve al catálogo y, si lo pidieron, se abren los pedidos encima.
    navegador.pop(_producto);
    if (verPedidos ?? false) {
      navegador.pushNamed(PedidosScreen.ruta, arguments: _api);
    }
  }

  /// Cierra el detalle, devolviendo el producto, y va a [destino].
  void _salir(VoidCallback destino) {
    Navigator.of(context).pop(_producto);
    destino();
  }

  Widget _amplio(int disponibles) => Scaffold(
    // Sin la barra del catálogo, la flecha va en la barra normal.
    appBar: widget.barra == null ? AppBar() : null,
    body: SafeArea(
      child: DetalleAmplio(
        producto: _producto,
        opcion: _opcion,
        cantidad: _cantidad,
        disponibles: disponibles,
        enviando: _enviando,
        alFavorito: _alternarFavorito,
        alCompartir: _compartir,
        alElegirOpcion: _elegirOpcion,
        alCambiarCantidad: _cambiarCantidad,
        alPedir: _hacerPedido,
        alAgregarCarrito: widget.alAgregarCarrito == null
            ? null
            : () => widget.alAgregarCarrito!(_opcion, _cantidad),
        barra: widget.barra?.call(_salir),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final disponibles = _api.disponibles(_opcion);
    final agotado = disponibles <= 0;

    // canPop: false para que la flecha del AppBar y el gesto atrás pasen por aquí
    // y siempre devuelvan el producto actualizado a la lista.
    return PopScope<Producto>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_producto);
      },
      child: RielCatalogo.deComputadora(context)
          ? _amplio(disponibles)
          : Scaffold(
              appBar: AppBar(
                title: Text(_producto.nombre.tr),
                backgroundColor: colores.surface,
              ),
              body: Centrado(
                ancho: 900,
                child: SafeArea(
                  // LayoutBuilder mide el ancho y el alto que le quedan a esta pantalla
                  // (el espacio del body, no el de todo el teléfono). Con menos de 600
                  // de ancho es un teléfono en vertical y la foto va arriba. Desde 600,
                  // que es donde Material pasa de pantalla compacta a mediana (teléfono
                  // acostado o tableta), sobra ancho y la foto va a un lado para que el
                  // texto no quede estirado ni la foto ocupe toda la altura.
                  child: LayoutBuilder(
                    builder: (context, medidas) {
                      final ancha = medidas.maxWidth >= 600;
                      // Acostado queda poco alto: el botón pierde el margen grande de
                      // abajo para que la información tenga espacio.
                      final bajo = medidas.maxHeight < 500;
                      final foto = ImagenProducto(
                        ruta: _producto.imagen,
                        nombre: _producto.nombre,
                        ancho: double.infinity,
                        alto: ancha ? 240 : 180,
                      );
                      final datos = _datos(disponibles, agotado);
                      return Column(
                        children: [
                          // Con scroll para que no se desborde al girar el teléfono.
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                              child: ancha
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(flex: 2, child: foto),
                                        const SizedBox(width: 24),
                                        Expanded(flex: 3, child: datos),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        foto,
                                        const SizedBox(height: 8),
                                        datos,
                                      ],
                                    ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              24,
                              0,
                              24,
                              bajo ? 8 : 60,
                            ),
                            child: _enviando
                                ? const SizedBox(
                                    height: 64,
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                : agotado
                                ? const SizedBox.shrink()
                                : BotonGrande(
                                    texto: 'Hacer pedido'.tr,
                                    onPressed: _hacerPedido,
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }

  /// Precio, favorito, productor, opciones y cantidad. Es el mismo bloque con
  /// la foto arriba o a un lado.
  Widget _datos(int disponibles, bool agotado) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final secundario = tema.bodyLarge!.copyWith(
      fontSize: 16,
      color: colores.secondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _opcion.precioTexto,
                  style: tema.headlineSmall!.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: colores.secondary,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: _producto.esFavorito
                  ? 'Quitar de favoritos'.tr
                  : 'Marcar como favorito'.tr,
              iconSize: 28,
              color: colores.secondary,
              onPressed: _alternarFavorito,
              icon: Icon(
                _producto.esFavorito
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
              ),
            ),
            IconButton(
              tooltip: 'Compartir'.tr,
              iconSize: 28,
              color: colores.secondary,
              onPressed: _compartir,
              icon: const Icon(Icons.share_rounded),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(_producto.productor, style: tema.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Categoría: {0}'.trCon([_producto.categoria.etiqueta]),
          style: secundario,
        ),
        const SizedBox(height: 14),
        Text(_producto.descripcion.tr, style: secundario.copyWith(height: 1.4)),
        if (_producto.opciones.length > 1) ...[
          const SizedBox(height: 18),
          Text(
            'Pedir por'.tr,
            style: tema.titleMedium!.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final (i, opcion) in _producto.opciones.indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: _tarjetaOpcion(opcion)),
              ],
            ],
          ),
        ],
        const SizedBox(height: 16),
        Text(
          agotado ? 'Agotado'.tr : 'Disponibles: {0}'.trCon([disponibles]),
          style: secundario,
        ),
        if (!agotado) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton.filledTonal(
                tooltip: 'Quitar una unidad'.tr,
                iconSize: 28,
                onPressed: _cantidad > 1 && !_enviando
                    ? () => _cambiarCantidad(-1)
                    : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              // Ancho mínimo y no fijo: con la letra del sistema al 200 % y 10
              // o más unidades el número crece en lugar de partirse o pisar
              // los botones; el total de la derecha se achica para dejarle
              // espacio.
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 64),
                child: Text(
                  '$_cantidad',
                  key: const Key('cantidad'),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  style: tema.headlineMedium,
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Agregar una unidad'.tr,
                iconSize: 28,
                onPressed: _cantidad < disponibles && !_enviando
                    ? () => _cambiarCantidad(1)
                    : null,
                icon: const Icon(Icons.add_rounded),
              ),
              // Se achica si la letra grande no deja espacio.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Total {0}'.trCon([
                      dinero(_opcion.precioCentavos * _cantidad),
                    ]),
                    style: tema.titleLarge!.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: colores.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Botón para elegir cómo pedir, con su precio.
  Widget _tarjetaOpcion(Producto opcion) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final elegida = opcion.id == _opcion.id;
    final color = elegida ? colores.onPrimary : colores.primary;
    return Semantics(
      button: true,
      selected: elegida,
      child: Material(
        color: elegida ? colores.primary : colores.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: elegida ? colores.primary : colores.outlineVariant,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _elegirOpcion(opcion),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(
              children: [
                Text(
                  'Por {0}'.trCon([opcion.unidad.tr]),
                  textAlign: TextAlign.center,
                  style: tema.titleMedium!.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  dinero(opcion.precioCentavos),
                  style: tema.bodyMedium!.copyWith(fontSize: 15, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
