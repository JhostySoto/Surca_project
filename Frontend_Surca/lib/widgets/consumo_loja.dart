import 'package:flutter/material.dart';

import '../data/consumo_loja_simulado.dart';
import '../data/unidades.dart';
import '../l10n/traductor.dart';

/// Lo que el modelo espera que más se consuma en Loja, con datos simulados.
class ConsumoLoja extends StatelessWidget {
  const ConsumoLoja({super.key, this.cuantos = 8});

  final int cuantos;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final lista = consumoLoja.take(cuantos).toList();
    final mayor = lista.isEmpty ? 1 : lista.first.libras;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Estimado para 2 semanas con datos simulados. Es una referencia, no una venta segura.'
              .tr,
          style: TextStyle(fontSize: 15, color: colores.secondary),
        ),
        const SizedBox(height: 12),
        for (final (i, p) in lista.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${i + 1}. ${p.producto}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${p.libras} ${'libras'.tr}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Text(
                  otrosPesos(p.libras),
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 14, color: colores.secondary),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: p.libras / mayor,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      switch (p.rumbo) {
                        1 => Icons.trending_up_rounded,
                        -1 => Icons.trending_down_rounded,
                        _ => Icons.trending_flat_rounded,
                      },
                      size: 22,
                      color: colores.secondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      switch (p.rumbo) {
                        1 => 'Va subiendo'.tr,
                        -1 => 'Va bajando'.tr,
                        _ => 'Se mantiene'.tr,
                      },
                      style: TextStyle(fontSize: 15, color: colores.secondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
