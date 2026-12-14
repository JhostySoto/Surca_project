import 'package:flutter/material.dart';

import '../../tema/tema_app.dart';
import '../../l10n/traductor.dart';

/// Piezas que comparten las pantallas de computadora.

Color fondoCaja(BuildContext context) {
  final colores = Theme.of(context).colorScheme;
  return colores.brightness == Brightness.light
      ? ColoresMarca.blanco
      : colores.surfaceContainerLow;
}

/// Recuadro blanco con borde y sombra suave.
BoxDecoration cajaAmplia(BuildContext context) => BoxDecoration(
  color: fondoCaja(context),
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
  boxShadow: const [
    BoxShadow(
      color: ColoresMarca.sombraSuave,
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ],
);

/// Flecha para regresar, junto al título de cada apartado. Hace lo mismo que
/// el gesto de volver, así cada pantalla decide a dónde.
class FlechaVolver extends StatelessWidget {
  const FlechaVolver({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Volver'.tr,
    iconSize: 28,
    color: Theme.of(context).colorScheme.primary,
    onPressed: () => Navigator.of(context).maybePop(),
    icon: const Icon(Icons.arrow_back_rounded),
  );
}

/// Dónde está la persona (por ejemplo "Catálogo / Mi carrito") y el título.
class MigasYTitulo extends StatelessWidget {
  const MigasYTitulo({super.key, required this.migas, required this.titulo});

  final String migas;
  final String titulo;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final textos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(migas, style: tema.bodyMedium!.copyWith(color: colores.secondary)),
        const SizedBox(height: 10),
        Text(
          titulo,
          style: tema.headlineMedium!.copyWith(
            fontFamily: 'NotoSerif',
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: colores.primary,
          ),
        ),
      ],
    );
    // La flecha queda a la altura del título.
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const FlechaVolver(),
        const SizedBox(width: 8),
        Flexible(child: textos),
      ],
    );
  }
}
