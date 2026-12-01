import 'package:flutter/material.dart';

import '../barra_liquida.dart';

/// Navegación lateral para ventanas anchas. Se puede desplazar si el alto o la
/// letra grande no dejan ver todas las secciones.
class RielCatalogo extends StatelessWidget {
  const RielCatalogo({
    super.key,
    required this.secciones,
    required this.actual,
    required this.alElegir,
  });

  final List<Seccion> secciones;
  final int actual;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, espacio) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: espacio.maxHeight),
          child: IntrinsicHeight(
            child: NavigationRail(
              backgroundColor: colores.surfaceContainerLow,
              indicatorColor: colores.primaryContainer,
              labelType: NavigationRailLabelType.all,
              selectedIndex: actual,
              onDestinationSelected: alElegir,
              destinations: [
                for (final seccion in secciones)
                  NavigationRailDestination(
                    icon: Icon(seccion.icono),
                    label: Text(seccion.texto),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
