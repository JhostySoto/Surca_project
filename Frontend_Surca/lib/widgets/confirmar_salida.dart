import 'package:flutter/material.dart';

import '../l10n/traductor.dart';

/// Cuida la flecha del AppBar y el gesto atrás de un formulario: si hay cambios
/// sin guardar, pregunta antes de salir.
class ConfirmarSalida extends StatelessWidget {
  const ConfirmarSalida({
    super.key,
    required this.escuchar,
    required this.hayCambios,
    this.ocupado = false,
    this.alRetroceder,
    required this.child,
  });

  /// Campos que, al cambiar, pueden permitir o impedir la salida.
  final List<Listenable> escuchar;
  final bool Function() hayCambios;

  /// Mientras se envía no se puede salir.
  final bool ocupado;

  /// Si se indica, volver hace esto en lugar de salir (volver al paso anterior).
  final VoidCallback? alRetroceder;
  final Widget child;

  Future<void> _volver(BuildContext context) async {
    if (ocupado) return;
    final retroceder = alRetroceder;
    if (retroceder != null) return retroceder();
    final salir = await showDialog<bool>(
      context: context,
      builder: (_) => const _DialogoSalir(),
    );
    // null es tocar fuera del aviso: la persona se queda.
    if (salir != true || !context.mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // Al escribir solo se actualiza el PopScope, no todo el formulario.
    return ListenableBuilder(
      listenable: Listenable.merge(escuchar),
      child: child,
      builder: (context, child) => PopScope(
        canPop: !ocupado && alRetroceder == null && !hayCambios(),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _volver(context);
        },
        child: child!,
      ),
    );
  }
}

class _DialogoSalir extends StatelessWidget {
  const _DialogoSalir();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Theme.of(context).colorScheme.surface,
      title: Text('¿Salir sin guardar?'.tr),
      content: Text(
        'Se perderá lo que escribiste.'.tr,
        style: const TextStyle(fontSize: 17),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'Seguir editando'.tr,
            style: const TextStyle(fontSize: 17),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text('Salir'.tr, style: const TextStyle(fontSize: 17)),
        ),
      ],
    );
  }
}
