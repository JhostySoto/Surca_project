import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Buscador del catálogo. El controlador llega desde quien lo crea y lo libera.
class CampoBusqueda extends StatelessWidget {
  const CampoBusqueda({super.key, required this.controlador});

  final TextEditingController controlador;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      // Se redibuja solo el campo, para mostrar u ocultar la equis.
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controlador,
        builder: (context, valor, _) => TextField(
          key: const Key('campo_busqueda'),
          controller: controlador,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Buscar papa, queso, frutas…',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: valor.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Borrar búsqueda',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: controlador.clear,
                  ),
            filled: true,
            fillColor: SurcaColors.blanco,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
}
