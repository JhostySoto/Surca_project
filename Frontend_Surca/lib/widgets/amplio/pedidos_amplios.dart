import 'package:flutter/material.dart';

import '../../models/demanda.dart';
import '../../models/pedido.dart';
import '../avance_pedido.dart';
import '../imagen_producto.dart';
import 'comunes.dart';
import '../../l10n/traductor.dart';

/// Los grupos de las pestañas.
enum _Grupo {
  activos('Pedidos activos'),
  entregados('Entregados'),
  rechazados('Rechazados');

  const _Grupo(this._titulo);

  final String _titulo;
  String get titulo => _titulo.tr;

  bool tiene(Pedido p) => switch (p.estado) {
    EstadoPedido.enviado || EstadoPedido.confirmado => this == activos,
    EstadoPedido.entregado => this == entregados,
    EstadoPedido.rechazado => this == rechazados,
  };
}

/// "Mis pedidos" en computadora: pestañas por estado y, en cada tarjeta, el
/// producto a la izquierda y su avance a la derecha.
class PedidosAmplios extends StatefulWidget {
  const PedidosAmplios({
    super.key,
    required this.pedidos,
    required this.alActualizar,
  });

  final List<Pedido> pedidos;

  /// Con mouse no se puede deslizar para recargar: hay un botón.
  final VoidCallback alActualizar;

  @override
  State<PedidosAmplios> createState() => _PedidosAmpliosState();
}

class _PedidosAmpliosState extends State<PedidosAmplios> {
  _Grupo _grupo = _Grupo.activos;

  @override
  Widget build(BuildContext context) {
    final visibles = widget.pedidos.where(_grupo.tiene).toList();
    final colores = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 20, 32, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MigasYTitulo(
                  migas: 'Catálogo  /  Mis pedidos'.tr,
                  titulo: 'Mis pedidos'.tr,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        children: [for (final g in _Grupo.values) _pestana(g)],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: widget.alActualizar,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text('Actualizar'.tr),
                    ),
                  ],
                ),
                Divider(height: 1, color: colores.outlineVariant),
                const SizedBox(height: 18),
                if (visibles.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text(
                      'No hay pedidos en esta pestaña.'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, color: colores.secondary),
                    ),
                  )
                else
                  for (final pedido in visibles) ...[
                    _Tarjeta(pedido: pedido),
                    const SizedBox(height: 16),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _pestana(_Grupo g) {
    final colores = Theme.of(context).colorScheme;
    final elegido = g == _grupo;
    final cantidad = widget.pedidos.where(g.tiene).length;
    return Semantics(
      selected: elegido,
      child: InkWell(
        onTap: () => setState(() => _grupo = g),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                width: 3,
                color: elegido ? colores.primary : Colors.transparent,
              ),
            ),
          ),
          child: Text(
            '${g.titulo} ($cantidad)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: elegido ? FontWeight.w700 : FontWeight.w500,
              color: elegido ? colores.primary : colores.secondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.pedido});

  final Pedido pedido;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final suave = tema.bodyMedium!.copyWith(
      fontSize: 14,
      color: colores.secondary,
    );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cajaAmplia(context),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                ImagenProducto(
                  ruta: pedido.imagen,
                  nombre: pedido.producto,
                  ancho: 90,
                  alto: 90,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pedido.producto,
                        style: tema.titleMedium!.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: colores.onSurface,
                        ),
                      ),
                      if (pedido.productor.isNotEmpty)
                        Text(pedido.productor, style: suave),
                      Text(
                        'Cantidad: {0} ({1}) · {2}'.trCon([
                          pedido.cantidad,
                          pedido.unidad.tr,
                          fechaCorta(pedido.creadoEn),
                        ]),
                        style: suave,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pedido.totalTexto,
                        style: tema.titleMedium!.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: colores.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(flex: 6, child: AvancePedido(estado: pedido.estado)),
        ],
      ),
    );
  }
}
