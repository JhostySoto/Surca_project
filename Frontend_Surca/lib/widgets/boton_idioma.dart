import 'package:flutter/material.dart';

import '../l10n/traductor.dart';
import '../tema/tema_app.dart';
import 'bandera_idioma.dart';

/// Cambia entre español e inglés. Muestra el idioma al que se va a pasar.
class BotonIdioma extends StatelessWidget {
  const BotonIdioma({super.key});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final ingles = ControlIdioma.instancia.esIngles;
    return Tooltip(
      message: ingles ? 'Cambiar a español' : 'Switch to English',
      child: TextButton.icon(
        onPressed: ControlIdioma.instancia.alternar,
        style: TextButton.styleFrom(
          backgroundColor: colores.brightness == Brightness.light
              ? ColoresMarca.blanco
              : colores.surfaceContainerLow,
          foregroundColor: colores.secondary,
          side: BorderSide(color: colores.outlineVariant),
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        icon: BanderaIdioma(ingles: !ingles, ancho: 22),
        label: Text(
          ingles ? 'ES' : 'EN',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// La misma elección, como fila del Perfil.
class OpcionIdioma extends StatelessWidget {
  const OpcionIdioma({super.key, this.detalle});

  /// Explicación bajo el título (computadora).
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final borde = BorderRadius.circular(20);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: colores.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: borde,
          side: BorderSide(color: colores.outlineVariant, width: 1.5),
        ),
        child: SwitchListTile(
          shape: RoundedRectangleBorder(borderRadius: borde),
          contentPadding: const EdgeInsets.all(12),
          value: ControlIdioma.instancia.esIngles,
          onChanged: (_) => ControlIdioma.instancia.alternar(),
          secondary: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colores.primaryContainer.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: const BanderaIdioma(ingles: true, ancho: 30),
          ),
          subtitle: detalle == null ? null : Text(detalle!),
          title: Text(
            'English',
            style: tema.textTheme.bodyMedium!.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: colores.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
