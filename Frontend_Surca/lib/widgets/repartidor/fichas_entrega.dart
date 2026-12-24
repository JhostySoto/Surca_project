import 'package:flutter/material.dart';

import '../../data/carrito.dart';
import '../../data/entrega_ejemplo.dart';
import '../../l10n/traductor.dart';
import 'colores_reparto.dart';

/// Piezas de la entrega que se ven igual en el teléfono y en la computadora.

/// Las notas del cliente, en amarillo para que no se pasen por alto.
class NotaEntrega extends StatelessWidget {
  const NotaEntrega(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tono = tonoAmarillo(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tono.fondo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.sticky_note_2_outlined, color: tono.letra),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notas:'.tr,
                  style: TextStyle(fontSize: 13, color: tono.letra),
                ),
                Text(
                  texto,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: tono.letra,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lo que hay que cobrar al entregar.
class CobroEntrega extends StatelessWidget {
  const CobroEntrega(this.entrega, {super.key});

  final EntregaSimulada entrega;

  @override
  Widget build(BuildContext context) {
    final tono = tonoAmarillo(context);
    Widget fila(String texto, String valor, double tamano, FontWeight peso) {
      final estilo = TextStyle(
        fontSize: tamano,
        fontWeight: peso,
        color: tono.letra,
      );
      return Row(
        children: [
          Expanded(child: Text(texto, style: estilo)),
          Text(valor, style: estilo),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tono.fondo, width: 2),
        color: tono.fondo.withValues(alpha: 0.45),
      ),
      child: Column(
        children: [
          fila('Envío'.tr, dinero(entrega.envioCentavos), 14, FontWeight.w500),
          const SizedBox(height: 2),
          fila(
            entrega.seCobraAlEntregar
                ? 'Cobrar al llegar'.tr
                : 'Pagado por transferencia'.tr,
            entrega.seCobraAlEntregar
                ? dinero(entrega.totalCentavos)
                : 'No cobrar'.tr,
            19,
            FontWeight.w800,
          ),
        ],
      ),
    );
  }
}
