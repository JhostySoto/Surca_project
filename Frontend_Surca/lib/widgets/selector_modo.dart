import 'package:flutter/material.dart';

import '../data/api_simulada.dart';

/// Menú de la barra superior para elegir qué responde la API simulada.
/// Es una ayuda para la demostración mientras no exista la API real.
class SelectorModo extends StatelessWidget {
  const SelectorModo({super.key, required this.actual, required this.alElegir});

  final ModoSimulado actual;
  final ValueChanged<ModoSimulado> alElegir;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ModoSimulado>(
      tooltip: 'Probar estados',
      icon: const Icon(Icons.science_outlined),
      initialValue: actual,
      onSelected: alElegir,
      itemBuilder: (_) => [
        for (final modo in ModoSimulado.values)
          PopupMenuItem(value: modo, child: Text(modo.etiqueta)),
      ],
    );
  }
}
