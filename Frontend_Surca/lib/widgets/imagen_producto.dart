import 'package:flutter/material.dart';

import '../data/fotos.dart';
import '../theme/app_theme.dart';

/// Foto de un producto con las esquinas redondeadas.
class ImagenProducto extends StatelessWidget {
  const ImagenProducto({
    super.key,
    required this.ruta,
    required this.nombre,
    this.ancho = 64,
    this.alto = 64,
  });

  final String ruta;
  final String nombre;
  final double ancho;
  final double alto;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: ancho,
        height: alto,
        color: SurcaColors.verdeSuave.withValues(alpha: 0.3),
        child: ruta.isEmpty
            ? const Icon(
                Icons.eco_rounded,
                color: SurcaColors.verdeOscuro,
                size: 36,
              )
            : Image(
                image: imagenDeProducto(ruta),
                width: ancho,
                height: alto,
                fit: BoxFit.cover,
                semanticLabel: nombre,
                // Si faltara la imagen se muestra un brote en su lugar.
                errorBuilder: (_, _, _) => const Icon(
                  Icons.eco_rounded,
                  color: SurcaColors.verdeOscuro,
                  size: 36,
                ),
              ),
      ),
    );
  }
}
