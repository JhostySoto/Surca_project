import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Aviso cuando el filtro no deja ningún producto.
class SinResultados extends StatelessWidget {
  const SinResultados({
    super.key,
    required this.mensaje,
    required this.alVerTodos,
  });

  final String mensaje;
  final VoidCallback alVerTodos;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 56,
              color: SurcaColors.verdeSuave,
            ),
            const SizedBox(height: 12),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 19, color: SurcaColors.marron),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: alVerTodos,
              child: const Text('Ver todos', style: TextStyle(fontSize: 17)),
            ),
          ],
        ),
      ),
    );
  }
}
