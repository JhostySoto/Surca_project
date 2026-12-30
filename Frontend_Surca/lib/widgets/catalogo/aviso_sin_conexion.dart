import 'package:flutter/material.dart';

import '../../l10n/traductor.dart';

/// Avisa que se está viendo la copia guardada y permite volver a intentar.
class AvisoSinConexion extends StatelessWidget {
  const AvisoSinConexion({
    super.key,
    required this.desde,
    required this.alReintentar,
  });

  /// Cuándo se descargó lo que se ve.
  final DateTime desde;
  final VoidCallback alReintentar;

  String get _fecha {
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(desde.day)}/${dos(desde.month)} '
        '${dos(desde.hour)}:${dos(desde.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Material(
        color: colores.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
          child: Row(
            children: [
              Icon(Icons.wifi_off_rounded, color: colores.secondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Sin conexión. Catálogo guardado el {0}; puede estar desactualizado.'
                      .trCon([_fecha]),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              TextButton(onPressed: alReintentar, child: Text('Reintentar'.tr)),
            ],
          ),
        ),
      ),
    );
  }
}
