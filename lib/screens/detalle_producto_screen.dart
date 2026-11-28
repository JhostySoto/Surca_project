import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/claves.dart';
import '../models/pedido.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';
import '../widgets/boton_grande.dart';
import '../widgets/dialogo_pedido.dart';
import '../widgets/formulario_cuenta.dart';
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
  int _cantidad = 1;
  bool _enviando = false;

  /// Identifica ESTE pedido. Si hay que reintentar se manda la misma clave,
  /// para que no se guarde dos veces. Cambia cuando el pedido ya se envió.
  String _clave = nuevaClave();

  @override
  void initState() {
    super.initState();
    _producto = widget.producto;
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

  String get _totalTexto =>
      '\$${(_producto.precioCentavos * _cantidad / 100).toStringAsFixed(2).replaceAll('.', ',')}';

  Future<bool> _confirmar() => confirmarPedido(
    context,
    detalles: [_producto.nombre, 'Cantidad: $_cantidad (${_producto.unidad})'],
    totalCentavos: _producto.precioCentavos * _cantidad,
  );

  Future<void> _hacerPedido() async {
    if (_enviando) return;
    if (!await _confirmar() || !mounted) return;
    setState(() => _enviando = true);

    final Pedido pedido;
    try {
      pedido = await _api.crearPedido(
        producto: _producto,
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
    final disponibles = _api.disponibles(_producto);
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
          child: Column(
            children: [
              // Con scroll para que no se desborde al girar el teléfono.
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          ImagenProducto(
                            ruta: _producto.imagen,
                            nombre: _producto.nombre,
                            ancho: double.infinity,
                            alto: 220,
                          ),
                          if (_producto.esFavorito)
                            const Positioned(
                              top: 12,
                              right: 12,
                              child: Icon(
                                Icons.favorite_rounded,
                                color: SurcaColors.marron,
                                size: 28,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _producto.precioTexto,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: SurcaColors.marron,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(_producto.productor, style: tema.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        'Categoría: ${_producto.categoria.etiqueta}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: SurcaColors.marron,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _producto.descripcion,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.4,
                          color: SurcaColors.marron,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        agotado ? 'Agotado' : 'Disponibles: $disponibles',
                        style: const TextStyle(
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
                                  'Total $_totalTexto',
                                  style: const TextStyle(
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
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Column(
                  children: [
                    if (_enviando)
                      const SizedBox(
                        height: 64,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (!agotado)
                      BotonGrande(
                        texto: 'Hacer pedido',
                        onPressed: _hacerPedido,
                      ),
                    TextButton.icon(
                      onPressed: _alternarFavorito,
                      icon: Icon(
                        _producto.esFavorito
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                      ),
                      label: Text(
                        _producto.esFavorito
                            ? 'Quitar de favoritos'
                            : 'Marcar como favorito',
                        style: const TextStyle(fontSize: 17),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
