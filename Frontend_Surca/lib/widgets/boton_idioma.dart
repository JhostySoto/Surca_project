import 'package:flutter/material.dart';

import '../l10n/traductor.dart';
import '../tema/tema_app.dart';
import 'bandera_idioma.dart';

/// Tamaño de los botones redondos de tema e idioma, para que se vean iguales.
const medidaBotonCabecera = Size(38, 38);

/// Cambia entre español e inglés. Muestra el idioma que está puesto.
class BotonIdioma extends StatelessWidget {
  const BotonIdioma({super.key, this.medida = medidaBotonCabecera});

  /// Tamaño fijo, para igualarlo con el botón de al lado.
  final Size medida;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final ingles = ControlIdioma.instancia.esIngles;
    return Tooltip(
      message: ingles ? 'Cambiar a español' : 'Switch to English',
      child: TextButton(
        onPressed: ControlIdioma.instancia.alternar,
        style: TextButton.styleFrom(
          backgroundColor: colores.brightness == Brightness.light
              ? ColoresMarca.blanco
              : colores.surfaceContainerLow,
          foregroundColor: colores.secondary,
          side: BorderSide(color: colores.outlineVariant),
          shape: const CircleBorder(),
          minimumSize: medida,
          fixedSize: medida,
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
        ),
        // La bandera arriba y las letras abajo, para que quepan en el círculo.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BanderaIdioma(ingles: ingles, ancho: 17),
            const SizedBox(height: 1),
            Text(
              ingles ? 'EN' : 'ES',
              textScaler: TextScaler.noScaling,
              style: const TextStyle(
                fontSize: 9.5,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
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
