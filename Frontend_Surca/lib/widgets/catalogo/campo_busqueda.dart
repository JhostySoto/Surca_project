import 'package:flutter/material.dart';

import '../../tema/tema_app.dart';

/// Buscador del catálogo. El controlador llega desde quien lo crea y lo libera.
class CampoBusqueda extends StatelessWidget {
  const CampoBusqueda({
    super.key,
    required this.controlador,
    this.sugerencia = 'Buscar papa, queso, frutas…',
    this.margen = const EdgeInsets.symmetric(horizontal: 24),
  });

  final TextEditingController controlador;

  /// Texto de ayuda dentro del campo vacío.
  final String sugerencia;

  /// Espacio alrededor del campo.
  final EdgeInsetsGeometry margen;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide(color: colores.outlineVariant, width: 1.2),
    );
    return Padding(
      padding: margen,
      // Se redibuja solo el campo, para mostrar u ocultar la equis.
      child: DecoratedBox(
        // La sombra lo separa del paisaje de la cabecera.
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: ColoresMarca.sombraSuave,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controlador,
          builder: (context, valor, _) => TextField(
            key: const Key('campo_busqueda'),
            controller: controlador,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: sugerencia,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: valor.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Borrar búsqueda',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: controlador.clear,
                    ),
              filled: true,
              fillColor: colores.brightness == Brightness.light
                  ? ColoresMarca.blanco
                  : colores.surfaceContainerLow,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: borde,
              enabledBorder: borde,
              focusedBorder: borde.copyWith(
                borderSide: BorderSide(color: colores.primary, width: 1.8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
