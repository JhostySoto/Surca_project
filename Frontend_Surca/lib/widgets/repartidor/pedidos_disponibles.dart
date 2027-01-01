import 'package:flutter/material.dart';

import '../../data/carrito.dart';
import '../../data/entrega_ejemplo.dart';
import '../../l10n/traductor.dart';
import 'colores_reparto.dart';

/// Pedidos que esperan repartidor. Cada quien decide si toma uno o lo descarta.
/// Son SIMULADOS: el reparto todavía no está en la API.
class PedidosDisponibles extends StatelessWidget {
  const PedidosDisponibles({
    super.key,
    required this.pedidos,
    required this.ocupado,
    required this.activo,
    required this.alTomar,
    required this.alDescartar,
    required this.alRestaurar,
    this.conTitulo = false,
    this.canton,
  });

  /// Cantón del repartidor: solo se listan pedidos de ahí.
  final String? canton;

  /// En el teléfono la cuenta va sobre la lista; en computadora ya está el
  /// título arriba.
  final bool conTitulo;

  final List<EntregaSimulada> pedidos;

  /// Inactivo no recibe pedidos.
  final bool activo;

  /// Con una entrega en curso no se puede tomar otra.
  final bool ocupado;
  final ValueChanged<EntregaSimulada> alTomar;
  final ValueChanged<EntregaSimulada> alDescartar;
  final VoidCallback alRestaurar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final amarillo = tonoAmarillo(context);
    if (!activo) {
      final rojo = tonoRojo(context);
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: rojo.fondo,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(Icons.do_not_disturb_on_outlined, size: 40, color: rojo.letra),
            const SizedBox(height: 10),
            Text(
              'Estás inactivo. Actívate para recibir pedidos.'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: rojo.letra, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (conTitulo) ...[
          Text(
            'Pedidos disponibles ({0})'.trCon([pedidos.length]),
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: colores.onSurface,
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (canton != null) ...[
          Text(
            'Solo ves pedidos de {0}'.trCon([canton!]),
            style: TextStyle(color: colores.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
        ],
        if (ocupado) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: amarillo.fondo,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Termina tu entrega actual para tomar otro pedido.'.tr,
              style: TextStyle(
                color: amarillo.letra,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (pedidos.isEmpty) ...[
          const SizedBox(height: 40),
          Icon(Icons.inbox_outlined, size: 48, color: colores.outline),
          const SizedBox(height: 8),
          Text('No hay más pedidos por ahora.'.tr, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: alRestaurar,
              child: Text('Ver de nuevo los rechazados'.tr),
            ),
          ),
        ] else
          LayoutBuilder(
            builder: (context, espacio) {
              final columnas = espacio.maxWidth >= 720 ? 2 : 1;
              final ancho = (espacio.maxWidth - 16 * (columnas - 1)) / columnas;
              return Wrap(
                spacing: 16,
                runSpacing: 14,
                children: [
                  for (final p in pedidos)
                    SizedBox(width: ancho, child: _tarjeta(context, p)),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _tarjeta(BuildContext context, EntregaSimulada p) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final amarillo = tonoAmarillo(context);
    final rojo = tonoRojo(context);
    final letraBoton = tema.labelLarge!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );
    final tenue = tema.bodyMedium!.copyWith(
      fontSize: 13,
      color: colores.onSurfaceVariant,
    );
    final texto = tema.bodyMedium!.copyWith(
      fontSize: 13.5,
      color: colores.onSurface,
    );

    /// Un extremo del recorrido: ícono, nombre y qué es.
    Widget lugar(IconData icono, Color color, String nombre, String que) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 22, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nombre,
                style: tema.bodyLarge!.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colores.onSurface,
                ),
              ),
              Text(que, style: tenue),
            ],
          ),
        ),
      ],
    );
    Widget detalle(IconData icono, Widget child) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 19, color: amarillo.letra),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pedido #{0}'.trCon([p.numero]),
                  style: tema.titleMedium!.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: colores.primary,
                  ),
                ),
              ),
              // Lo que gana el repartidor, a la vista antes de decidir.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: amarillo.fondo.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Ganancia: {0}'.trCon([dinero(p.envioCentavos)]),
                  style: TextStyle(
                    color: amarillo.letra,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Un pedido real no trae tiempo ni distancia.
          if (p.minutos > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colores.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 17,
                      color: colores.primary,
                    ),
                    const SizedBox(width: 5),
                    Text('{0} min'.trCon([p.minutos]), style: texto),
                    Text('  •  ', style: texto),
                    Icon(
                      Icons.location_on_outlined,
                      size: 17,
                      color: colores.primary,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        '{0} de distancia'.trCon([p.distancia]),
                        style: texto,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          lugar(
            Icons.agriculture_rounded,
            colores.primary,
            p.finca,
            'Punto de origen'.tr,
          ),
          // Puntos que unen el origen con el destino.
          Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 2,
                    height: 4,
                    margin: const EdgeInsets.only(top: 2),
                    color: colores.outlineVariant,
                  ),
              ],
            ),
          ),
          lugar(
            Icons.location_on_rounded,
            rojo.letra,
            p.destino,
            'Destino del cliente'.tr,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: colores.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                detalle(
                  Icons.inventory_2_outlined,
                  Text(
                    'Productos: {0}'.trCon([
                      p.productos.map((x) => x.texto).join(' • '),
                    ]),
                    style: texto,
                  ),
                ),
                detalle(
                  p.seCobraAlEntregar
                      ? Icons.payments_outlined
                      : Icons.swap_horiz_rounded,
                  Text.rich(
                    TextSpan(
                      text: p.seCobraAlEntregar
                          ? '${'Cobrar al llegar:'.tr} '
                          : '${'Pagado por transferencia:'.tr} ',
                      children: [
                        TextSpan(
                          text: p.seCobraAlEntregar
                              ? dinero(p.totalCentavos)
                              : 'no cobrar'.tr,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    style: texto,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              TextButton(
                onPressed: () => alDescartar(p),
                style: TextButton.styleFrom(
                  foregroundColor: rojo.letra,
                  backgroundColor: rojo.fondo,
                  textStyle: letraBoton,
                  minimumSize: const Size(0, 50),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  shape: const StadiumBorder(),
                ),
                child: Text('Rechazar'.tr),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: FilledButton(
                  onPressed: ocupado ? null : () => alTomar(p),
                  style: FilledButton.styleFrom(
                    textStyle: letraBoton,
                    minimumSize: const Size(0, 50),
                    shape: const StadiumBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // En pantallas angostas se achica, sin partirse en dos líneas.
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Tomar pedido'.tr, maxLines: 1),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Aviso de la sección de entregas cuando todavía no se ha tomado ninguna.
class SinEntrega extends StatelessWidget {
  const SinEntrega({super.key, required this.alVerPedidos});

  final VoidCallback alVerPedidos;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_shipping_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 10),
          Text('No tienes una entrega en curso.'.tr),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: alVerPedidos,
            child: Text('Ver pedidos disponibles'.tr),
          ),
        ],
      ),
    );
  }
}
