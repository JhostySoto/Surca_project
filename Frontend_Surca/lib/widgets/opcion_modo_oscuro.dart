import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/control_tema.dart';

/// Fila del perfil para pasar entre el tema claro y el oscuro.
class OpcionModoOscuro extends StatelessWidget {
  const OpcionModoOscuro({super.key});

  @override
  Widget build(BuildContext context) {
    final borde = BorderRadius.circular(20);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: SurcaColors.blanco,
        shape: RoundedRectangleBorder(
          borderRadius: borde,
          side: BorderSide(color: SurcaColors.borde, width: 1.5),
        ),
        child: SwitchListTile(
          shape: RoundedRectangleBorder(borderRadius: borde),
          contentPadding: const EdgeInsets.all(12),
          value: SurcaColors.oscuro,
          onChanged: (oscuro) => ControlTema.instancia.value = oscuro
              ? ThemeMode.dark
              : ThemeMode.light,
          secondary: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: SurcaColors.verdeSuave.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.dark_mode_rounded,
              size: 30,
              color: SurcaColors.verdeOscuro,
            ),
          ),
          title: Text(
            'Modo oscuro',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: SurcaColors.tinta,
            ),
          ),
        ),
      ),
    );
  }
}
