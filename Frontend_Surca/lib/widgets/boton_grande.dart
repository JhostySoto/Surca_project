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
    this.pildora = false,
    this.icono,
  });

  final String texto;
  final VoidCallback onPressed;
  final bool principal;

  /// Variante crema, para fondos verdes.
  final bool claro;

  /// Extremos redondos, sombra y ancho según el texto, para la bienvenida.
  final bool pildora;

  /// Ícono que acompaña al texto, a su derecha.
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final estilo = claro
        ? FilledButton.styleFrom(
            backgroundColor: SurcaFijos.crema,
            foregroundColor: SurcaFijos.verdeOscuro,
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
      width: pildora ? null : double.infinity,
      height: pildora ? null : 64,
      child: FilledButton(
        style: estilo.copyWith(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(pildora ? 32 : 18),
            ),
          ),
          elevation: pildora ? const WidgetStatePropertyAll(5) : null,
          minimumSize: pildora
              ? const WidgetStatePropertyAll(Size(264, 58))
              : null,
          padding: pildora
              ? const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 34, vertical: 8),
                )
              : null,
        ),
        onPressed: onPressed,
        // Sin color propio: el texto toma el color de primer plano del botón.
        child: Row(
          mainAxisSize: pildora ? MainAxisSize.min : MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: pildora ? 22 : 20,
                  fontWeight: pildora ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
            if (icono != null) ...[
              const SizedBox(width: 10),
              Icon(icono, size: pildora ? 24 : 26),
            ],
          ],
        ),
      ),
    );
  }
}
