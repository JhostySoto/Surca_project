import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../l10n/textos.dart';
import '../l10n/textos_pedidos.dart';
import '../models/pedido.dart';
import '../widgets/avance_pedido.dart';
import '../widgets/carga_datos.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/productor/encabezado_productor.dart';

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

  /// Cambia al actualizar, para volver a pedir los pedidos.
  int _version = 0;

  Future<void> _actualizar() async => setState(() => _version++);

  @override
  Widget build(BuildContext context) {
    // En la barra de abajo el título va sobre el paisaje del fondo, si hay alto.
    final conPaisaje =
        widget.enPestana && MediaQuery.sizeOf(context).height >= 500;
    final textos = context.textos;
    final lista = CargaDatos<List<Pedido>>(
      key: ValueKey(_version),
      cargar: _api.obtenerPedidos,
      estaVacio: (pedidos) => pedidos.isEmpty,
      textoCarga: textos.cargandoPedidos,
      tituloVacio: textos.sinPedidosTitulo,
      textoVacio: textos.sinPedidosTexto,
      // Deslizar hacia abajo trae lo que el productor haya confirmado.
      conDatos: (context, pedidos) => RefreshIndicator(
        onRefresh: _actualizar,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          itemCount: pedidos.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _TarjetaPedido(pedido: pedidos[i]),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: widget.enPestana ? Colors.transparent : null,
      appBar: conPaisaje
          ? null
          : AppBar(
              title: Text(textos.misPedidos),
              backgroundColor: widget.enPestana ? Colors.transparent : null,
              automaticallyImplyLeading: !widget.enPestana,
              primary: !widget.enPestana,
            ),
      // SafeArea para que la lista no quede debajo de la muesca ni de la
      // barra de gestos, sobre todo con el teléfono acostado.
      body: SafeArea(
        child: conPaisaje
            ? Column(
                children: [
                  EncabezadoProductor(titulo: textos.misPedidos),
                  Expanded(child: lista),
                ],
              )
            : lista,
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
    final textos = context.textos;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        children: [
          Row(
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
                    if (pedido.productor.isNotEmpty)
                      Text(
                        pedido.productor,
                        style: tema.bodyMedium!.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: colores.secondary,
                        ),
                      ),
                    Text(
                      textos.cantidadYFecha(
                        textos.cantidadDe(pedido.cantidad, pedido.unidad),
                        pedido.creadoEn,
                      ),
                      style: tema.bodyMedium!.copyWith(
                        fontSize: 15,
                        color: colores.secondary,
                      ),
                    ),
                    Text(
                      textos.totalDePedido(pedido.totalCentavos),
                      style: tema.titleMedium!.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: colores.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AvancePedido(estado: pedido.estado),
        ],
      ),
    );
  }
}
