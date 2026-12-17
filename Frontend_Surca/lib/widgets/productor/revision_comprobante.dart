import 'package:flutter/material.dart';

import '../../data/almacen_pagos.dart';
import '../../l10n/traductor.dart';
import '../../models/pedido.dart';
import '../aviso_flotante.dart';

/// Franja arriba de los pedidos: cuántos comprobantes esperan revisión.
class AvisoComprobantes extends StatelessWidget {
  const AvisoComprobantes({super.key, required this.cuantos});

  final int cuantos;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 4, 24, 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colores.tertiaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.receipt_long_rounded, color: colores.onTertiaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              cuantos == 1
                  ? 'Tienes 1 comprobante de pago por revisar.'.tr
                  : 'Tienes {0} comprobantes de pago por revisar.'.trCon([
                      cuantos,
                    ]),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colores.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cómo paga el comprador este pedido. Con transferencia muestra el estado del
/// comprobante y el botón para revisarlo.
class SeccionPago extends StatelessWidget {
  const SeccionPago({super.key, required this.pedido, required this.comprador});

  final Pedido pedido;
  final String comprador;

  @override
  Widget build(BuildContext context) {
    final pago = AlmacenPagos.instancia.pagoDe(pedido.id);
    if (pago == null) return const SizedBox.shrink();
    final colores = Theme.of(context).colorScheme;
    final (icono, color) = switch ((pago.forma, pago.estado)) {
      (FormaDePago.alRecibir, _) => (
        Icons.payments_outlined,
        colores.secondary,
      ),
      (_, EstadoComprobante.porRevisar) => (
        Icons.hourglass_top_rounded,
        colores.tertiary,
      ),
      (_, EstadoComprobante.valido) => (
        Icons.verified_rounded,
        colores.primary,
      ),
      (_, EstadoComprobante.rechazado) => (Icons.cancel_rounded, colores.error),
    };
    final texto = pago.esTransferencia
        ? '{0} · {1}'.trCon([pago.forma.etiqueta, pago.estado.etiqueta])
        : pago.forma.etiqueta;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icono, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  texto,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (pago.esTransferencia &&
              pedido.estado == EstadoPedido.enviado) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: Key('ver_comprobante_${pedido.id}'),
              onPressed: () => revisarComprobante(
                context,
                pedido: pedido,
                comprador: comprador,
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
              ),
              icon: const Icon(Icons.receipt_long_rounded),
              label: Text(
                pago.estado == EstadoComprobante.porRevisar
                    ? 'Revisar comprobante'.tr
                    : 'Ver comprobante'.tr,
              ),
            ),
            if (pago.estado == EstadoComprobante.porRevisar)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Revisa en tu banco que el dinero llegó antes de confirmar '
                          'y despachar.'
                      .tr,
                  style: TextStyle(fontSize: 13, color: colores.secondary),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Muestra la captura del comprobante en grande. El productor dice si el
/// dinero llegó a su cuenta (válido) o no (no válido).
Future<void> revisarComprobante(
  BuildContext context, {
  required Pedido pedido,
  required String comprador,
}) async {
  final pago = AlmacenPagos.instancia.pagoDe(pedido.id);
  final comprobante = pago?.comprobante;
  if (pago == null) return;
  final resultado = await showDialog<EstadoComprobante>(
    context: context,
    builder: (contexto) {
      final colores = Theme.of(contexto).colorScheme;
      return Dialog(
        backgroundColor: colores.surface,
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Comprobante de {0}'.trCon([comprador]),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '{0} · {1}'.trCon([pedido.producto, pedido.totalTexto]),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: colores.secondary),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: comprobante == null
                      ? const SizedBox(
                          height: 120,
                          child: Icon(Icons.image_not_supported_outlined),
                        )
                      : InteractiveViewer(
                          child: Image.memory(
                            comprobante,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const SizedBox(
                              height: 120,
                              child: Icon(Icons.broken_image_outlined),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Una captura se puede falsificar: confirma en tu banco que '
                        'el dinero llegó.'
                    .tr,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: colores.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              if (pago.estado == EstadoComprobante.porRevisar) ...[
                FilledButton.icon(
                  onPressed: () =>
                      Navigator.of(contexto).pop(EstadoComprobante.valido),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  icon: const Icon(Icons.verified_rounded),
                  label: Text(
                    'Sí, el dinero llegó'.tr,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.of(contexto).pop(EstadoComprobante.rechazado),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colores.error,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.cancel_outlined),
                  label: Text(
                    'No es válido'.tr,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
              TextButton(
                onPressed: () => Navigator.of(contexto).pop(),
                child: Text('Cerrar'.tr, style: const TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (resultado == null || !context.mounted) return;
  AlmacenPagos.instancia.revisar(pedido.id, resultado);
  mostrarAvisoFlotante(
    context,
    resultado == EstadoComprobante.valido
        ? 'Pago verificado. Ya puedes confirmar el pedido.'.tr
        : 'Marcaste el comprobante como no válido.'.tr,
    tipo: resultado == EstadoComprobante.valido
        ? TipoAviso.exito
        : TipoAviso.info,
  );
}
