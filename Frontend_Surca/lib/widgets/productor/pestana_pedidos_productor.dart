import 'package:flutter/material.dart';

import '../../data/api_simulada.dart';
import '../../models/pedido.dart';
import '../carga_datos.dart';
import '../imagen_producto.dart';
import 'encabezado_productor.dart';
import '../../l10n/traductor.dart';

/// La sección Pedidos del productor: los que le hicieron, separados por estado,
/// con los botones para rechazar, confirmar o marcar como entregado.
class PestanaPedidosProductor extends StatefulWidget {
  const PestanaPedidosProductor({super.key, required this.api});

  final ApiSimulada api;

  @override
  State<PestanaPedidosProductor> createState() =>
      _PestanaPedidosProductorState();
}

class _PestanaPedidosProductorState extends State<PestanaPedidosProductor> {
  static List<(String, EstadoPedido)> get _grupos => <(String, EstadoPedido)>[
    ('Nuevos'.tr, EstadoPedido.enviado),
    ('Confirmados'.tr, EstadoPedido.confirmado),
    ('Entregados'.tr, EstadoPedido.entregado),
    ('Rechazados'.tr, EstadoPedido.rechazado),
  ];

  // Al cambiar este número se vuelve a pedir la lista.
  int _version = 0;
  EstadoPedido _grupo = EstadoPedido.enviado;

  // Id del pedido que se está guardando, para no tocarlo dos veces.
  String? _ocupado;

  Future<void> _cambiar(
    Pedido pedido,
    EstadoPedido estado,
    String aviso,
  ) async {
    if (_ocupado != null) return;
    setState(() => _ocupado = pedido.id);
    final mensajes = ScaffoldMessenger.of(context);
    try {
      await widget.api.cambiarEstadoPedido(pedido.id, estado);
      if (!mounted) return;
      setState(() {
        _ocupado = null;
        _version++;
      });
      mensajes
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(aviso)));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _ocupado = null);
      mensajes
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.mensaje)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EncabezadoProductor(titulo: 'Pedidos'.tr),
        Expanded(
          child: CargaDatos<List<PedidoRecibido>>(
            key: ValueKey(_version),
            cargar: widget.api.obtenerPedidosRecibidos,
            estaVacio: (pedidos) => pedidos.isEmpty,
            textoCarga: 'Cargando tus pedidos…'.tr,
            tituloVacio: 'Aún no tienes pedidos'.tr,
            textoVacio: 'Cuando un comprador te pida algo, aparecerá aquí.'.tr,
            conDatos: (context, pedidos) {
              final visibles = [
                for (var i = 0; i < pedidos.length; i++)
                  if (pedidos[i].pedido.estado == _grupo)
                    (numero: pedidos.length - i, recibido: pedidos[i]),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Grupos(
                    pedidos: pedidos,
                    grupos: _grupos,
                    actual: _grupo,
                    alElegir: (g) => setState(() => _grupo = g),
                  ),
                  Expanded(
                    child: visibles.isEmpty
                        ? Center(
                            child: Text(
                              'No hay pedidos en esta lista.'.tr,
                              style: TextStyle(
                                fontSize: 17,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
                            itemCount: visibles.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 14),
                            itemBuilder: (context, i) => _TarjetaPedido(
                              numero: visibles[i].numero,
                              recibido: visibles[i].recibido,
                              ocupado:
                                  _ocupado == visibles[i].recibido.pedido.id,
                              alCambiar: _cambiar,
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Las pastillas para pasar de Nuevos a Confirmados, Entregados o Rechazados.
class _Grupos extends StatelessWidget {
  const _Grupos({
    required this.pedidos,
    required this.grupos,
    required this.actual,
    required this.alElegir,
  });

  final List<PedidoRecibido> pedidos;
  final List<(String, EstadoPedido)> grupos;
  final EstadoPedido actual;
  final ValueChanged<EstadoPedido> alElegir;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        itemCount: grupos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (texto, estado) = grupos[i];
          final cuantos = pedidos
              .where((r) => r.pedido.estado == estado)
              .length;
          return ChoiceChip(
            label: Text('$texto ($cuantos)'),
            selected: actual == estado,
            onSelected: (_) => alElegir(estado),
          );
        },
      ),
    );
  }
}

class _TarjetaPedido extends StatelessWidget {
  const _TarjetaPedido({
    required this.numero,
    required this.recibido,
    required this.ocupado,
    required this.alCambiar,
  });

  final int numero;
  final PedidoRecibido recibido;
  final bool ocupado;
  final Future<void> Function(Pedido, EstadoPedido, String) alCambiar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final pedido = recibido.pedido;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  recibido.comprador,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: colores.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                haceTiempo(pedido.creadoEn),
                style: TextStyle(fontSize: 14, color: colores.secondary),
              ),
            ],
          ),
          Text(
            'Pedido {0}'.trCon([numero]),
            style: TextStyle(fontSize: 15, color: colores.secondary),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colores.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                ImagenProducto(
                  ruta: pedido.imagen,
                  nombre: pedido.producto,
                  ancho: 40,
                  alto: 40,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${pedido.producto} · ${pedido.cantidad} ${pedido.unidad.tr}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, color: colores.onSurface),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Total'.tr,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: colores.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                pedido.totalTexto,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: colores.secondary,
                ),
              ),
            ],
          ),
          if (pedido.estado == EstadoPedido.enviado) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: ocupado
                        ? null
                        : () => alCambiar(
                            pedido,
                            EstadoPedido.rechazado,
                            'Pedido de {0} rechazado'.trCon([
                              recibido.comprador,
                            ]),
                          ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text('Rechazar'.tr),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: ocupado
                        ? null
                        : () => alCambiar(
                            pedido,
                            EstadoPedido.confirmado,
                            'Pedido de {0} confirmado'.trCon([
                              recibido.comprador,
                            ]),
                          ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text('Confirmar'.tr),
                  ),
                ),
              ],
            ),
          ] else if (pedido.estado == EstadoPedido.confirmado) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: ocupado
                  ? null
                  : () => alCambiar(
                      pedido,
                      EstadoPedido.entregado,
                      'Pedido de {0} entregado'.trCon([recibido.comprador]),
                    ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text('Marcar como entregado'.tr),
            ),
          ],
        ],
      ),
    );
  }
}
