import 'package:flutter/material.dart';

/// Título de una sección del productor. El fondo de acuarela lo pone
/// [FondoAcuarela], una sola vez para todas las secciones.
class EncabezadoProductor extends StatelessWidget {
  const EncabezadoProductor({super.key, required this.titulo});

  final String titulo;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return SizedBox(
      // Alto hasta donde terminan las lomas del fondo.
      height: 160,
      child: Stack(
        children: [
          Positioned(
            left: 24,
            right: 120,
            top: 12,
            child: Text(
              titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'NotoSerif',
                fontSize: 30,
                height: 1.12,
                fontWeight: FontWeight.w700,
                color: colores.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
