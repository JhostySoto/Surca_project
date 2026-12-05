import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../models/demanda.dart';
import '../models/pedido.dart';
import '../widgets/carga_datos.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/selector_modo.dart';

/// Mis pedidos: historial del comprador (GET /api/pedidos).
class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key, this.api, this.enPestana = false});

  /// Dentro de la barra de abajo no lleva flecha para volver.
  final bool enPestana;

  static const ruta = '/pedidos';

  /// Usa la API que mandó la pantalla anterior, para respetar su mismo estado.
  static PedidosScreen desdeRuta(BuildContext context) => PedidosScreen(
    api: ModalRoute.of(context)?.settings.arguments as ApiSimulada?,
  );

  /// Permite pasar otra API en las pruebas.
  final ApiSimulada? api;

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  late final ApiSimulada _api = widget.api ?? ApiSimulada();

  // Al cambiar este número se vuelve a pedir la información.
  int _version = 0;

  void _cambiarModo(ModoSimulado modo) {
    setState(() {
      _api.modo = modo;
      _version++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis pedidos'),
        automaticallyImplyLeading: !widget.enPestana,
        primary: !widget.enPestana,
        actions: [SelectorModo(actual: _api.modo, alElegir: _cambiarModo)],
      ),
      // SafeArea para que la lista no quede debajo de la muesca ni de la
      // barra de gestos, sobre todo con el teléfono acostado.
      body: SafeArea(
        child: CargaDatos<List<Pedido>>(
          key: ValueKey(_version),
          cargar: _api.obtenerPedidos,
          estaVacio: (pedidos) => pedidos.isEmpty,
          textoCarga: 'Cargando tus pedidos…',
          tituloVacio: 'Aún no tienes pedidos',
          textoVacio: 'Cuando hagas uno desde el catálogo, aparecerá aquí.',
          conDatos: (context, pedidos) => ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: pedidos.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _TarjetaPedido(pedido: pedidos[i]),
          ),
        ),
      ),
    );
  }
}

class _TarjetaPedido extends StatelessWidget {
  const _TarjetaPedido({required this.pedido});

  final Pedido pedido;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final rechazado = pedido.estado == EstadoPedido.rechazado;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Row(
        children: [
          ImagenProducto(ruta: pedido.imagen, nombre: pedido.producto),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pedido.producto,
                  style: tema.titleLarge!.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: colores.primary,
                  ),
                ),
                Text(
                  'Cantidad: ${pedido.cantidad} (${pedido.unidad}) · '
                  '${fechaCorta(pedido.creadoEn)}',
                  style: tema.bodyMedium!.copyWith(
                    fontSize: 15,
                    color: colores.secondary,
                  ),
                ),
                Text(
                  'Total ${pedido.totalTexto}',
                  style: tema.titleMedium!.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: colores.secondary,
                  ),
                ),
                const SizedBox(height: 4),
                Chip(
                  label: Text(pedido.estado.etiqueta),
                  // El rechazado va en tono tierra para que no parezca aprobado.
                  backgroundColor:
                      (rechazado ? colores.secondary : colores.primaryContainer)
                          .withValues(alpha: rechazado ? 0.15 : 0.6),
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
