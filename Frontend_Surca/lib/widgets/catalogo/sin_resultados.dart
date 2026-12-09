import 'package:flutter/material.dart';

import '../../l10n/textos.dart';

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
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            const SizedBox(height: 12),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontSize: 19,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: alVerTodos,
              child: Text(context.textos.verTodos),
            ),
          ],
        ),
      ),
    );
  }
}
