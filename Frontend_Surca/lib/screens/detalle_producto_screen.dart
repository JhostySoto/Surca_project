import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/carrito.dart' show dinero;
import '../data/claves.dart';
import '../models/pedido.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';
import '../widgets/boton_grande.dart';
import '../widgets/dialogo_pedido.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/hoja_compartir.dart';
import '../widgets/imagen_producto.dart';
import 'pedido_enviado_screen.dart';
import 'pedidos_screen.dart';

/// Detalle de un producto: se elige la cantidad y se hace el pedido. Al salir
/// (flecha del AppBar o gesto atrás), devuelve el producto con los cambios.
class DetalleProductoScreen extends StatefulWidget {
  const DetalleProductoScreen({super.key, required this.producto, this.api});

  final Producto producto;

  /// Permite pasar otra API en las pruebas.
  final ApiSimulada? api;

  @override
  State<DetalleProductoScreen> createState() => _DetalleProductoScreenState();
}

class _DetalleProductoScreenState extends State<DetalleProductoScreen> {
  late final ApiSimulada _api = widget.api ?? ApiSimulada();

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
    'Mira ${_producto.nombre} en Surca: ${_opcion.precioTexto}. '
    '(Datos de demostración)',
  );

  Future<bool> _confirmar() => confirmarPedido(
    context,
    detalles: [_opcion.nombre, 'Cantidad: $_cantidad (${_opcion.unidad})'],
    totalCentavos: _opcion.precioCentavos * _cantidad,
  );

  Future<void> _hacerPedido() async {
    if (_enviando) return;
    if (!await _confirmar() || !mounted) return;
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
    if (verPedidos ?? false) navegador.pushNamed(PedidosScreen.ruta);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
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
      child: Scaffold(
        appBar: AppBar(
          title: Text(_producto.nombre),
          backgroundColor: SurcaColors.crema,
        ),
        body: SafeArea(
          // LayoutBuilder mide el ancho libre. Desde 600 (teléfono acostado o
          // tableta) la foto pasa a un lado y los datos usan todo el alto.
          child: LayoutBuilder(
            builder: (context, espacio) {
              final ancho = espacio.maxWidth >= 600;
              final foto = ImagenProducto(
                ruta: _producto.imagen,
                nombre: _producto.nombre,
                ancho: double.infinity,
                alto: ancho ? double.infinity : 180,
              );
              final datos = Column(
                children: [
                  // Con scroll para que no se desborde.
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!ancho) ...[foto, const SizedBox(height: 8)],

                          Row(
                            children: [
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _opcion.precioTexto,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: SurcaColors.marron,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: _producto.esFavorito
                                    ? 'Quitar de favoritos'
                                    : 'Marcar como favorito',
                                iconSize: 28,
                                color: SurcaColors.marron,
                                onPressed: _alternarFavorito,
                                icon: Icon(
                                  _producto.esFavorito
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Compartir',
                                iconSize: 28,
                                color: SurcaColors.marron,
                                onPressed: _compartir,
                                icon: const Icon(Icons.share_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(_producto.productor, style: tema.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            'Categoría: ${_producto.categoria.etiqueta}',
                            style: TextStyle(
                              fontSize: 16,
                              color: SurcaColors.marron,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _producto.descripcion,
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.4,
                              color: SurcaColors.marron,
                            ),
                          ),
                          if (_producto.opciones.length > 1) ...[
                            const SizedBox(height: 18),
                            Text(
                              'Pedir por',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: SurcaColors.verdeOscuro,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                for (final (i, opcion)
                                    in _producto.opciones.indexed) ...[
                                  if (i > 0) const SizedBox(width: 12),
                                  Expanded(child: _tarjetaOpcion(opcion)),
                                ],
                              ],
                            ),
                          ],
                          const SizedBox(height: 16),
                          Text(
                            agotado ? 'Agotado' : 'Disponibles: $disponibles',
                            style: TextStyle(
                              fontSize: 16,
                              color: SurcaColors.marron,
                            ),
                          ),
                          if (!agotado) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                IconButton.filledTonal(
                                  tooltip: 'Quitar una unidad',
                                  iconSize: 28,
                                  onPressed: _cantidad > 1 && !_enviando
                                      ? () => _cambiarCantidad(-1)
                                      : null,
                                  icon: const Icon(Icons.remove_rounded),
                                ),
                                SizedBox(
                                  width: 64,
                                  child: Text(
                                    '$_cantidad',
                                    key: const Key('cantidad'),
                                    textAlign: TextAlign.center,
                                    style: tema.headlineMedium,
                                  ),
                                ),
                                IconButton.filledTonal(
                                  tooltip: 'Agregar una unidad',
                                  iconSize: 28,
                                  onPressed:
                                      _cantidad < disponibles && !_enviando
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
                                      'Total ${dinero(_opcion.precioCentavos * _cantidad)}',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: SurcaColors.verdeOscuro,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      0,
                      24,
                      espacio.maxHeight < 500 ? 12 : 60,
                    ),
                    child: _enviando
                        ? const SizedBox(
                            height: 64,
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : agotado
                        ? const SizedBox.shrink()
                        : BotonGrande(
                            texto: 'Hacer pedido',
                            onPressed: _hacerPedido,
                          ),
                  ),
                ],
              );
              if (!ancho) return datos;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 0, 16),
                      child: foto,
                    ),
                  ),
                  Expanded(flex: 3, child: datos),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Botón para elegir cómo pedir, con su precio.
  Widget _tarjetaOpcion(Producto opcion) {
    final elegida = opcion.id == _opcion.id;
    final color = elegida ? SurcaColors.crema : SurcaColors.verdeOscuro;
    return Semantics(
      button: true,
      selected: elegida,
      child: Material(
        color: elegida ? SurcaColors.verdeOscuro : SurcaColors.blanco,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: elegida ? SurcaColors.verdeOscuro : SurcaColors.borde,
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
                  'Por ${opcion.unidad}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  dinero(opcion.precioCentavos),
                  style: TextStyle(fontSize: 15, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
