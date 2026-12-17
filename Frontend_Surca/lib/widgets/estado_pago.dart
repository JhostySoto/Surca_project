import 'package:flutter/material.dart';

import '../data/almacen_pagos.dart';
import '../l10n/traductor.dart';

/// Lo que ve el comprador sobre el pago de su pedido: si paga al recibir o en
/// qué va la revisión de su comprobante. No muestra nada si no hay pago anotado.
class EstadoPago extends StatelessWidget {
  const EstadoPago({super.key, required this.pedidoId});

  final String pedidoId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AlmacenPagos.instancia,
      builder: (context, _) {
        final pago = AlmacenPagos.instancia.pagoDe(pedidoId);
        if (pago == null) return const SizedBox.shrink();
        final colores = Theme.of(context).colorScheme;
        final (icono, color, texto) = !pago.esTransferencia
            ? (
                Icons.payments_outlined,
                colores.secondary,
                'Pagas al recibir'.tr,
              )
            : switch (pago.estado) {
                EstadoComprobante.porRevisar => (
                  Icons.hourglass_top_rounded,
                  colores.tertiary,
                  'El productor está revisando tu comprobante'.tr,
                ),
                EstadoComprobante.valido => (
                  Icons.verified_rounded,
                  colores.primary,
                  'Pago verificado por el productor'.tr,
                ),
                EstadoComprobante.rechazado => (
                  Icons.cancel_rounded,
                  colores.error,
                  'El productor no pudo verificar tu pago. Escríbele o paga '
                          'al recibir.'
                      .tr,
                ),
              };
        return Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icono, size: 18, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  texto,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
