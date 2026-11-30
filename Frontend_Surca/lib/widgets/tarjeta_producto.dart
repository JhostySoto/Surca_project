import 'package:flutter/material.dart';

import '../data/carrito.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';
import 'imagen_producto.dart';

/// Cuadro de un producto en el catálogo. Avisa con [onTap] cuando lo tocan y,
/// si recibe [alAgregar], muestra el botón para sumarlo al carrito.
///
/// La foto ocupa el alto que sobra después de los textos.
class TarjetaProducto extends StatelessWidget {
  const TarjetaProducto({
    super.key,
    required this.producto,
    required this.onTap,
    this.alAgregar,
  });

  final Producto producto;
  final VoidCallback onTap;
  final VoidCallback? alAgregar;

  @override
  Widget build(BuildContext context) {
    final borde = BorderRadius.circular(20);
    return Material(
      color: SurcaColors.blanco,
      shape: RoundedRectangleBorder(
        borderRadius: borde,
        side: const BorderSide(color: SurcaColors.borde, width: 1.5),
      ),
      child: InkWell(
        borderRadius: borde,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ImagenProducto(
                      ruta: producto.imagen,
                      nombre: producto.nombre,
                      ancho: double.infinity,
                      alto: double.infinity,
                    ),
                    // El corazón aparece cuando se marcó como favorito.
                    if (producto.esFavorito)
                      const Positioned(
                        top: 6,
                        right: 6,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: SurcaColors.crema,
                          child: Icon(
                            Icons.favorite_rounded,
                            size: 17,
                            color: SurcaColors.marron,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                producto.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: SurcaColors.verdeOscuro,
                ),
              ),
              const SizedBox(height: 2),
              _Etiqueta(producto.categoria.etiqueta),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dinero(producto.precioCentavos),
                          style: const TextStyle(
                            fontSize: 19,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: SurcaColors.marron,
                          ),
                        ),
                        Text(
                          'por ${producto.unidad}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.2,
                            color: SurcaColors.marron,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (alAgregar != null)
                    IconButton.filled(
                      tooltip: 'Agregar ${producto.nombre} al carrito',
                      onPressed: alAgregar,
                      visualDensity: VisualDensity.compact,
                      style: IconButton.styleFrom(
                        backgroundColor: SurcaColors.verdeOscuro,
                        foregroundColor: SurcaColors.crema,
                      ),
                      icon: const Icon(Icons.add_rounded),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Categoría del producto en una pastilla verde suave.
class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: SurcaColors.verdeSuave.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, color: SurcaColors.verdeOscuro),
      ),
    );
  }
}
