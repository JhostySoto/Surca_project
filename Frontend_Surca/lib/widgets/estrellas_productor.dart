import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/calificaciones.dart';
import '../l10n/traductor.dart';
import '../models/pedido.dart';
import 'aviso_flotante.dart';

/// Color de las estrellas, legible sobre fondo claro y oscuro.
const colorEstrella = Color(0xFFD89B2B);

/// "★ 4,8" con el promedio de un productor. Si nadie ha opinado no ocupa lugar.
class PromedioProductor extends StatelessWidget {
  const PromedioProductor(
    this.productor, {
    super.key,
    this.conTotal = false,
    this.tamano = 14,
  });

  final String productor;

  /// Añade cuántas personas opinaron.
  final bool conTotal;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Calificaciones.instancia,
      builder: (context, _) {
        final dato = Calificaciones.instancia.de(productor);
        if (dato == null) return const SizedBox.shrink();
        final valor = dato.promedio.toStringAsFixed(1).replaceAll('.', ',');
        final opiniones = dato.total == 1
            ? '1 opinión'.tr
            : '{0} opiniones'.trCon([dato.total]);
        return Semantics(
          label: '{0} de 5 estrellas, {1}'.trCon([valor, opiniones]),
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star_rounded, size: tamano + 3, color: colorEstrella),
              const SizedBox(width: 3),
              Text(
                conTotal ? '$valor · $opiniones' : valor,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontSize: tamano,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// En un pedido entregado: cinco estrellas para calificar a quien lo vendió.
class CalificarProductor extends StatefulWidget {
  const CalificarProductor({super.key, required this.pedido});

  final Pedido pedido;

  @override
  State<CalificarProductor> createState() => _CalificarProductorState();
}

class _CalificarProductorState extends State<CalificarProductor> {
  bool _enviando = false;

  Future<void> _calificar(int estrellas) async {
    if (_enviando) return;
    setState(() => _enviando = true);
    try {
      await Calificaciones.instancia.calificar(widget.pedido, estrellas);
      if (mounted) mostrarAvisoFlotante(context, '¡Gracias por tu opinión!'.tr);
    } on ApiException catch (e) {
      if (mounted) mostrarAvisoFlotante(context, e.mensaje);
    }
    if (mounted) setState(() => _enviando = false);
  }

  @override
  Widget build(BuildContext context) {
    final pedido = widget.pedido;
    if (pedido.estado != EstadoPedido.entregado || pedido.productor.isEmpty) {
      return const SizedBox.shrink();
    }
    final colores = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: Calificaciones.instancia,
      builder: (context, _) {
        final puestas = Calificaciones.instancia.mias(pedido.productor);
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                puestas == 0
                    ? 'Califica a {0}'.trCon([pedido.productor])
                    : 'Tu calificación'.tr,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colores.secondary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      key: Key('estrella_${pedido.id}_$i'),
                      tooltip: i == 1
                          ? '1 estrella'.tr
                          : '{0} estrellas'.trCon([i]),
                      onPressed: _enviando ? null : () => _calificar(i),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 36,
                        height: 36,
                      ),
                      icon: Icon(
                        i <= puestas
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 26,
                        color: colorEstrella,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
