import 'dart:math';

import 'package:flutter/material.dart';

import '../models/demanda.dart';
import '../theme/app_theme.dart';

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
          'Es una guía para planificar, no una venta segura. Una semana es alta '
          'o baja cuando cambia 15 % o más frente a tu promedio.\n'
          'Calculado el ${fechaCorta(demanda.generadoEn)}',
          style: const TextStyle(fontSize: 14, color: SurcaColors.marron),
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
        color: SurcaColors.blanco,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SurcaColors.borde, width: 1.5),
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
    if (falta <= 0) return 'Te alcanza para las dos semanas.';
    final primera = demanda.semanas.first.cantidad.round();
    if (disponibles >= primera) {
      return 'Te alcanza para la primera semana. Te faltan $falta para '
          'completar las dos.';
    }
    return 'No te alcanza. Te faltan $falta para las dos semanas.';
  }

  @override
  Widget build(BuildContext context) {
    final alcanza = demanda.total <= disponibles;
    final color = alcanza ? SurcaColors.verdeOscuro : SurcaColors.marron;
    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'En 2 semanas podrían pedirte',
            style: const TextStyle(fontSize: 17, color: SurcaColors.marron),
          ),
          Text(
            '${demanda.total}',
            style: const TextStyle(
              fontSize: 52,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: SurcaColors.verdeOscuro,
            ),
          ),
          Text(
            'Unidad de venta: ${demanda.unidad}. Hoy tienes $disponibles.',
            style: const TextStyle(fontSize: 15, color: SurcaColors.marron),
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
        ? 'Igual a tu promedio'
        : '${cambio.abs()} % ${cambio > 0 ? 'más' : 'menos'} que tu promedio';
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
                  'Semana del ${fechaCorta(semana.inicio)}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: SurcaColors.verdeOscuro,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(icono, size: 20, color: SurcaColors.marron),
                    const SizedBox(width: 6),
                    Text(
                      nivel.etiqueta,
                      style: const TextStyle(
                        fontSize: 16,
                        color: SurcaColors.marron,
                      ),
                    ),
                  ],
                ),
                if (demanda.anteriores.isNotEmpty)
                  Text(
                    comparacion,
                    style: const TextStyle(
                      fontSize: 14,
                      color: SurcaColors.marron,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '${semana.cantidad.round()}',
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w700,
              color: SurcaColors.verdeOscuro,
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
    const texto = TextStyle(fontSize: 12, color: SurcaColors.marron);
    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Antes y lo que viene',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: SurcaColors.verdeOscuro,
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
                              ? SurcaColors.verdeSuave
                              : SurcaColors.verdeOscuro,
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
          const Text(
            'Claro: pedidos anteriores. Oscuro: estimación.',
            style: texto,
          ),
        ],
      ),
    );
  }
}
