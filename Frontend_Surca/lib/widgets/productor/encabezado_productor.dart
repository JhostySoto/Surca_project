import 'package:flutter/material.dart';

/// Título de una sección del productor. El fondo de acuarela lo pone
/// [FondoAcuarela], una sola vez para todas las secciones.
class EncabezadoProductor extends StatelessWidget {
  const EncabezadoProductor({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.accion,
  });

  final String titulo;

  /// Frase bajo el título y botón a la derecha (vistas de computadora).
  final String? subtitulo;
  final Widget? accion;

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
            top: subtitulo == null ? 12 : 32,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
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
                if (subtitulo case final texto?) ...[
                  const SizedBox(height: 6),
                  Text(
                    texto,
                    style: TextStyle(fontSize: 16, color: colores.secondary),
                  ),
                ],
              ],
            ),
          ),
          if (accion case final boton?)
            Positioned(right: 24, top: 56, child: boton),
        ],
      ),
    );
  }
}
