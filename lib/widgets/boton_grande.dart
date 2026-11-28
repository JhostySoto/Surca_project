import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Botón amplio para usar con una mano.
class BotonGrande extends StatelessWidget {
  const BotonGrande({
    super.key,
    required this.texto,
    required this.onPressed,
    this.principal = true,
    this.claro = false,
  });

  final String texto;
  final VoidCallback onPressed;
  final bool principal;

  /// Variante crema, para fondos verdes.
  final bool claro;

  @override
  Widget build(BuildContext context) {
    final estilo = claro
        ? FilledButton.styleFrom(
            backgroundColor: SurcaColors.crema,
            foregroundColor: SurcaColors.verdeOscuro,
          )
        : principal
        ? FilledButton.styleFrom(
            backgroundColor: SurcaColors.verdeOscuro,
            foregroundColor: SurcaColors.crema,
          )
        : FilledButton.styleFrom(
            backgroundColor: SurcaColors.marron,
            foregroundColor: SurcaColors.crema,
          );
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: FilledButton(
        style: estilo.copyWith(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
        onPressed: onPressed,
        // Sin color propio: el texto toma el color de primer plano del botón.
        child: Text(
          texto,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
