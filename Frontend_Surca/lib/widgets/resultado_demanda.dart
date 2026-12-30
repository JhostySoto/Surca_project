import 'dart:math';

import 'package:flutter/material.dart';

import '../models/demanda.dart';
import '../l10n/traductor.dart';

/// Resultado de la predicción: si alcanza el producto, cómo viene cada semana
/// y la comparación con las semanas anteriores.
class ResultadoDemanda extends StatelessWidget {
  const ResultadoDemanda({
    super.key,
    required this.demanda,
    required this.disponibles,
  });

  final DemandaEstimada demanda;

  /// Unidades que el productor tiene hoy.
  final int disponibles;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (demanda.aviso.isNotEmpty) ...[
          Text(
            demanda.aviso.tr,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
          const SizedBox(height: 12),
        ],
        _Resumen(demanda: demanda, disponibles: disponibles),
        const SizedBox(height: 12),
        for (final semana in demanda.semanas) ...[
          _Semana(demanda: demanda, semana: semana),
          const SizedBox(height: 12),
        ],
        if (demanda.anteriores.isNotEmpty) ...[
          _Grafica(demanda: demanda),
          const SizedBox(height: 16),
        ],
        Text(
          (demanda.anteriores.isEmpty
                  ? 'Es una guía para planificar, no una venta segura.\nCalculado el {0}'
                  : 'Es una guía para planificar, no una venta segura. Una semana es alta o baja cuando cambia 15 % o más frente a tu promedio.\nCalculado el {0}')
              .trCon([fechaCorta(demanda.generadoEn)]),
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontSize: 14,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
      ],
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1.5,
        ),
      ),
      child: child,
    );
  }
}

/// Lo más importante: cuánto podrían pedir y si alcanza.
class _Resumen extends StatelessWidget {
  const _Resumen({required this.demanda, required this.disponibles});

  final DemandaEstimada demanda;
  final int disponibles;

  String get _mensaje {
    final falta = demanda.total - disponibles;
    if (falta <= 0) return 'Te alcanza para las dos semanas.'.tr;
    final primera = demanda.semanas.first.cantidad.round();
    if (disponibles >= primera) {
      return 'Te alcanza para la primera semana. Te faltan {0} para completar las dos.'
          .trCon([falta]);
    }
    return 'No te alcanza. Te faltan {0} para las dos semanas.'.trCon([falta]);
  }

  @override
  Widget build(BuildContext context) {
    final alcanza = demanda.total <= disponibles;
    final color = alcanza
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.secondary;
    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'En 2 semanas podrían pedirte'.tr,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 17,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
          Text(
            '${demanda.total}',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 52,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Text(
            'Unidad de venta: {0}. Hoy tienes {1}.'.trCon([
              demanda.unidad.tr,
              disponibles,
            ]),
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 15,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  alcanza
                      ? Icons.check_circle_rounded
                      : Icons.warning_amber_rounded,
                  color: color,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _mensaje,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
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

class _Semana extends StatelessWidget {
  const _Semana({required this.demanda, required this.semana});

  final DemandaEstimada demanda;
  final SemanaEstimada semana;

  @override
  Widget build(BuildContext context) {
    final nivel = demanda.nivel(semana);
    final cambio = demanda.cambio(semana);
    final comparacion = cambio == 0
        ? 'Igual a tu promedio'.tr
        : '{0} % {1} que tu promedio'.trCon([
            cambio.abs(),
            cambio > 0 ? 'más'.tr : 'menos'.tr,
          ]);
    final icono = switch (nivel) {
      NivelDemanda.alta => Icons.trending_up_rounded,
      NivelDemanda.normal => Icons.trending_flat_rounded,
      NivelDemanda.baja => Icons.trending_down_rounded,
    };
    return _Tarjeta(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Semana del {0}'.trCon([fechaCorta(semana.inicio)]),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                // Sin semanas anteriores no hay con qué compararla.
                if (demanda.anteriores.isNotEmpty)
                  Row(
                    children: [
                      Icon(
                        icono,
                        size: 20,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        nivel.etiqueta,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: 16,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                if (demanda.anteriores.isNotEmpty)
                  Text(
                    comparacion,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '${semana.cantidad.round()}',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 40,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Barras de las semanas anteriores (claras) y las estimadas (oscuras).
class _Grafica extends StatelessWidget {
  const _Grafica({required this.demanda});

  final DemandaEstimada demanda;

  static const _altoBarra = 110.0;

  @override
  Widget build(BuildContext context) {
    final todas = [...demanda.anteriores, ...demanda.semanas];
    final mayor = todas.map((s) => s.cantidad).reduce(max);
    final texto = Theme.of(context).textTheme.bodyMedium!
        .copyWith(fontSize: 12, color: Theme.of(context).colorScheme.secondary);
    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Antes y lo que viene'.tr,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, s) in todas.indexed)
                Expanded(
                  child: Column(
                    children: [
                      Text('${s.cantidad.round()}', style: texto),
                      const SizedBox(height: 4),
                      Container(
                        height: mayor == 0
                            ? 0
                            : _altoBarra * s.cantidad / mayor,
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          color: i < demanda.anteriores.length
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Theme.of(context).colorScheme.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(fechaCorta(s.inicio), style: texto),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            // En el modo oscuro los tonos de las barras se invierten.
            (Theme.of(context).brightness == Brightness.dark)
                ? 'Oscuro: pedidos anteriores. Claro: estimación.'.tr
                : 'Claro: pedidos anteriores. Oscuro: estimación.'.tr,
            style: texto,
          ),
        ],
      ),
    );
  }
}
