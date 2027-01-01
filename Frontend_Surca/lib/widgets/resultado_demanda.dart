import 'dart:math';

import 'package:flutter/material.dart';

import '../data/unidades.dart';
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

  // Pensada para leerse sin esfuerzo: primero la respuesta, con letra grande,
  // y después el detalle.
  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (demanda.aviso.isNotEmpty) ...[
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: colores.secondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  demanda.aviso.tr,
                  style: TextStyle(fontSize: 15, color: colores.secondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        _Resumen(demanda: demanda, disponibles: disponibles),
        const SizedBox(height: 22),
        const _Titulo('Semana por semana'),
        for (final semana in demanda.semanas) ...[
          _Semana(demanda: demanda, semana: semana),
          const SizedBox(height: 12),
        ],
        if (demanda.anteriores.isNotEmpty) ...[
          const SizedBox(height: 10),
          const _Titulo('Antes y lo que viene'),
          _Grafica(demanda: demanda),
          const SizedBox(height: 16),
        ],
        Text(
          (demanda.anteriores.isEmpty
                  ? 'Es una guía para planificar, no una venta segura.\nCalculado el {0}'
                  : 'Es una guía para planificar, no una venta segura. Una semana es alta o baja cuando cambia 15 % o más frente a tu promedio.\nCalculado el {0}')
              .trCon([fechaCorta(demanda.generadoEn)]),
          style: TextStyle(fontSize: 15, height: 1.4, color: colores.secondary),
        ),
      ],
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      texto.tr,
      style: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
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
    final colores = Theme.of(context).colorScheme;
    final noche = colores.brightness == Brightness.dark;
    final alcanza = demanda.total <= disponibles;
    // Verde si alcanza, naranja tierra si falta: se distingue de lejos.
    final color = alcanza
        ? colores.primary
        : Color(noche ? 0xFFFFB68A : 0xFFA4420F);
    Widget cifra(IconData icono, String titulo, String numero, int cantidad) =>
        _Tarjeta(
          child: Column(
            children: [
              Icon(icono, size: 30, color: colores.primary),
              const SizedBox(height: 6),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  numero,
                  style: TextStyle(
                    fontSize: 48,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: colores.primary,
                  ),
                ),
              ),
              Text(
                nombreUnidad(demanda.unidad, cantidad),
                style: TextStyle(fontSize: 16, color: colores.secondary),
              ),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color, width: 2),
          ),
          child: Column(
            children: [
              Icon(
                alcanza
                    ? Icons.check_circle_rounded
                    : Icons.warning_amber_rounded,
                size: 64,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                alcanza ? '¡Sí te alcanza!'.tr : 'Te puede faltar'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _mensaje,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: cifra(
                  Icons.inventory_2_outlined,
                  'Hoy tienes'.tr,
                  '$disponibles',
                  disponibles,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: cifra(
                  Icons.shopping_basket_outlined,
                  'Podrían pedirte en 2 semanas'.tr,
                  '${demanda.total}',
                  demanda.total,
                ),
              ),
            ],
          ),
        ),
      ],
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
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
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
                        size: 24,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        nivel.etiqueta,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: 17,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                if (demanda.anteriores.isNotEmpty)
                  Text(
                    comparacion,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontSize: 15,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                '${semana.cantidad.round()}',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontSize: 40,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              Text(
                nombreUnidad(demanda.unidad, semana.cantidad.round()),
                style: TextStyle(
                  fontSize: 15,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ],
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
        .copyWith(fontSize: 14, color: Theme.of(context).colorScheme.secondary);
    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
