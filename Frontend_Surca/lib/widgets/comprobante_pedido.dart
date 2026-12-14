import 'package:flutter/material.dart';

import '../data/carrito.dart';
import '../models/demanda.dart';
import '../models/pedido.dart';
import '../l10n/traductor.dart';

/// Resumen del pedido recién enviado, con el aspecto de un comprobante: qué se
/// pidió, a cuánto, cuándo y el total. No es una factura.
class ComprobantePedido extends StatelessWidget {
  const ComprobantePedido({super.key, required this.pedidos});

  final List<Pedido> pedidos;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final apagado = colores.onSurface.withValues(alpha: 0.6);
    final total = pedidos.fold(0, (suma, p) => suma + p.totalCentavos);
    final primero = pedidos.first;
    final hora =
        '${primero.creadoEn.hour.toString().padLeft(2, '0')}:'
        '${primero.creadoEn.minute.toString().padLeft(2, '0')}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long_rounded, color: colores.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Resumen del pedido'.tr,
                  style: texto.titleMedium!.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colores.primary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colores.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  primero.estado.etiqueta,
                  style: texto.bodySmall!.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colores.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '{0} a las {1}'.trCon([fechaCorta(primero.creadoEn), hora]),
            style: texto.bodyMedium!.copyWith(fontSize: 14, color: apagado),
          ),
          _Separador(color: colores.outline.withValues(alpha: 0.5)),
          for (final p in pedidos)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.producto,
                          style: texto.bodyLarge!.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: colores.onSurface,
                          ),
                        ),
                        Text(
                          '${p.cantidad} ${p.unidad.tr} × '
                          '${dinero(p.precioUnitarioCentavos)}',
                          style: texto.bodyMedium!.copyWith(
                            fontSize: 14,
                            color: apagado,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    dinero(p.totalCentavos),
                    style: texto.bodyLarge!.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: colores.secondary,
                    ),
                  ),
                ],
              ),
            ),
          _Separador(color: colores.outline.withValues(alpha: 0.5)),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Total {0}'.trCon([dinero(total)]),
              style: texto.titleLarge!.copyWith(
                fontSize: 24,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: colores.primary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Comprobante de demostración. No es una factura.'.tr,
            textAlign: TextAlign.center,
            style: texto.bodySmall!.copyWith(fontSize: 12, color: apagado),
          ),
        ],
      ),
    );
  }
}

/// Línea punteada, como la de un comprobante impreso.
class _Separador extends StatelessWidget {
  const _Separador({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SizedBox(
        height: 1,
        width: double.infinity,
        child: CustomPaint(painter: _PintorPuntos(color)),
      ),
    );
  }
}

class _PintorPuntos extends CustomPainter {
  const _PintorPuntos(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), pintura);
    }
  }

  @override
  bool shouldRepaint(_PintorPuntos anterior) => anterior.color != color;
}
