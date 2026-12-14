import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../l10n/textos.dart';
import '../l10n/textos_pedidos.dart';

/// En qué va un pedido: sus pasos (enviado, confirmado, entregado) y una frase
/// que lo explica. Si el productor lo rechaza, el camino termina ahí.
class AvancePedido extends StatelessWidget {
  const AvancePedido({super.key, required this.estado});

  final EstadoPedido estado;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final rechazado = estado == EstadoPedido.rechazado;
    final pasos = rechazado
        ? const [EstadoPedido.enviado, EstadoPedido.rechazado]
        : const [
            EstadoPedido.enviado,
            EstadoPedido.confirmado,
            EstadoPedido.entregado,
          ];
    final actual = pasos.indexOf(estado);
    final apagado = colores.outlineVariant;

    Color color(int i) {
      if (i > actual) return apagado;
      // El rechazo va en tono tierra para que no parezca aprobado.
      return pasos[i] == EstadoPedido.rechazado
          ? colores.secondary
          : colores.primary;
    }

    Widget linea(int i, {required bool visible}) => Expanded(
      child: Container(
        height: 3,
        color: visible ? color(i) : Colors.transparent,
      ),
    );

    return Semantics(
      label: context.textos.estadoParaLector(
        context.textos.estado(estado),
        context.textos.explicacionDe(estado),
      ),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < pasos.length; i++)
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          linea(i, visible: i > 0),
                          Icon(
                            i > actual
                                ? Icons.radio_button_unchecked_rounded
                                : pasos[i] == EstadoPedido.rechazado
                                ? Icons.cancel_rounded
                                : Icons.check_circle_rounded,
                            size: 24,
                            color: color(i),
                          ),
                          linea(i + 1, visible: i < pasos.length - 1),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Con letra grande una palabra larga ("Confirmed") se
                      // achica en vez de partirse en dos líneas.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          context.textos.estado(pasos[i]),
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.center,
                          style: tema.bodyMedium!.copyWith(
                            fontSize: 13,
                            fontWeight: i == actual
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: i > actual ? colores.outline : color(i),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.textos.explicacionDe(estado),
            style: tema.bodyMedium!.copyWith(
              fontSize: 15,
              color: colores.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
