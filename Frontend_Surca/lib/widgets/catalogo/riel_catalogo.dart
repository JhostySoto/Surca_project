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

  /// Ventana de computadora: el menú se abre, con el nombre junto al ícono.
  static bool deComputadora(BuildContext context) {
    final ventana = MediaQuery.sizeOf(context);
    return ventana.width >= 1000 && ventana.height >= 600;
  }

  /// Nombre de la app arriba del menú abierto.
  static Widget marca(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
    child: Text(
      'Surca',
      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
        fontFamily: 'NotoSerif',
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );

  final List<Seccion> secciones;
  final int actual;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final abierto = deComputadora(context);
    return LayoutBuilder(
      builder: (context, espacio) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: espacio.maxHeight),
          child: IntrinsicHeight(
            child: NavigationRail(
              backgroundColor: colores.surfaceContainerLow,
              indicatorColor: colores.primaryContainer,
              extended: abierto,
              minExtendedWidth: 220,
              leading: abierto ? marca(context) : null,
              labelType: abierto
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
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
