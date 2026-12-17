import 'package:flutter/material.dart';

import '../theme/control_tema.dart';
import '../l10n/traductor.dart';

/// Fila del perfil para pasar entre el tema claro y el oscuro.
class OpcionModoOscuro extends StatelessWidget {
  const OpcionModoOscuro({super.key, this.detalle});

  /// Explicación bajo el título (computadora).
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    final borde = BorderRadius.circular(20);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: borde,
          side: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 1.5,
          ),
        ),
        child: SwitchListTile(
          shape: RoundedRectangleBorder(borderRadius: borde),
          contentPadding: const EdgeInsets.all(12),
          value: (Theme.of(context).brightness == Brightness.dark),
          onChanged: (oscuro) => ControlTema.instancia.value = oscuro
              ? ThemeMode.dark
              : ThemeMode.light,
          secondary: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer
                  .withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.dark_mode_rounded,
              size: 30,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          subtitle: detalle == null ? null : Text(detalle!),
          title: Text(
            'Modo oscuro'.tr,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
