import 'package:flutter/material.dart';

import '../data/fotos.dart';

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
        color: Theme.of(context).colorScheme.primaryContainer
            .withValues(alpha: 0.3),
        child: ruta.isEmpty
            ? Icon(
                Icons.eco_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 36,
              )
            : Image(
                image: imagenDeProducto(ruta),
                width: ancho,
                height: alto,
                fit: BoxFit.cover,
                semanticLabel: nombre,
                // Si faltara la imagen se muestra un brote en su lugar.
                errorBuilder: (_, _, _) => Icon(
                  Icons.eco_rounded,
                  color: Theme.of(context).colorScheme.primary,
                  size: 36,
                ),
              ),
      ),
    );
  }
}
