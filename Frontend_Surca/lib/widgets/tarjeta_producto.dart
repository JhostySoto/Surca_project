import 'package:flutter/material.dart';

import '../data/carrito.dart';
import '../l10n/textos.dart';
import '../models/producto.dart';
import 'imagen_producto.dart';

/// Cuadro de un producto en el catálogo. Avisa con [onTap] cuando lo tocan y,
/// si recibe [alAgregar], muestra el botón para sumarlo al carrito.
///
/// La foto ocupa el alto que sobra después de los textos y lleva la categoría
/// en una pastilla arriba a la derecha.
class TarjetaProducto extends StatelessWidget {
  const TarjetaProducto({
    super.key,
    required this.producto,
    required this.onTap,
    this.alAgregar,
    this.horizontal = false,
  });

  final Producto producto;
  final VoidCallback onTap;
  final VoidCallback? alAgregar;

  /// Foto a un lado y textos al otro. Se usa con el teléfono acostado, donde
  /// una tarjeta angosta cortaría los nombres.
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    if (horizontal) {
      return _TarjetaHorizontal(
        producto: producto,
        onTap: onTap,
        alAgregar: alAgregar,
      );
    }
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final borde = BorderRadius.circular(22);
    return Material(
      color: colores.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: borde,
        side: BorderSide(color: colores.outlineVariant, width: 1.5),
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
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _PastillaCategoria(
                        context.textos.categoria(producto.categoria),
                      ),
                    ),
                    // El corazón aparece cuando se marcó como favorito.
                    if (producto.esFavorito)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: colores.surface,
                          child: Icon(
                            Icons.favorite_rounded,
                            size: 17,
                            color: colores.secondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                producto.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: texto.titleMedium!.copyWith(
                  fontSize: 19,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
              Text(
                producto.productor,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: texto.bodyMedium!.copyWith(
                  fontSize: 14,
                  height: 1.3,
                  color: colores.onSurface.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  // La unidad va debajo para que todos los precios se vean del
                  // mismo tamaño, aunque la unidad sea larga.
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Solo se achica si la persona usa letra muy grande.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            dinero(producto.precioCentavos),
                            style: texto.titleMedium!.copyWith(
                              fontSize: 21,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: colores.secondary,
                            ),
                          ),
                        ),
                        Text(
                          '/ ${context.textos.unidadDeVenta(producto.unidad)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: texto.bodyMedium!.copyWith(
                            fontSize: 14,
                            height: 1.15,
                            color: colores.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (alAgregar != null)
                    IconButton.filled(
                      tooltip: context.textos.agregarAlCarrito(producto.nombre),
                      onPressed: alAgregar,
                      // Círculo chico; el área para tocar sigue siendo amplia.
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 34,
                        height: 34,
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

/// Categoría del producto, sobre la foto.
class _PastillaCategoria extends StatelessWidget {
  const _PastillaCategoria(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colores.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        texto,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: colores.primary,
        ),
      ),
    );
  }
}

/// La misma tarjeta en horizontal: la foto a la izquierda y los datos a la
/// derecha, con el nombre en hasta dos líneas.
class _TarjetaHorizontal extends StatelessWidget {
  const _TarjetaHorizontal({
    required this.producto,
    required this.onTap,
    this.alAgregar,
  });

  final Producto producto;
  final VoidCallback onTap;
  final VoidCallback? alAgregar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final borde = BorderRadius.circular(22);
    return Material(
      color: colores.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: borde,
        side: BorderSide(color: colores.outlineVariant, width: 1.5),
      ),
      child: InkWell(
        borderRadius: borde,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              SizedBox(
                width: 96,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ImagenProducto(
                      ruta: producto.imagen,
                      nombre: producto.nombre,
                      ancho: double.infinity,
                      alto: double.infinity,
                    ),
                    if (producto.esFavorito)
                      Positioned(
                        top: 4,
                        left: 4,
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: colores.surface,
                          child: Icon(
                            Icons.favorite_rounded,
                            size: 15,
                            color: colores.secondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      producto.nombre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: texto.titleMedium!.copyWith(
                        fontSize: 18,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        color: colores.primary,
                      ),
                    ),
                    Text(
                      '${producto.productor} · '
                      '${context.textos.categoria(producto.categoria)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: texto.bodySmall!.copyWith(
                        fontSize: 13,
                        height: 1.2,
                        color: colores.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                dinero(producto.precioCentavos),
                                style: texto.titleMedium!.copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: colores.secondary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '/ ${context.textos.unidadDeVenta(producto.unidad)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: texto.bodySmall!.copyWith(
                                    fontSize: 13,
                                    color: colores.onSurface.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (alAgregar != null)
                          IconButton.filled(
                            tooltip: context.textos.agregarAlCarrito(
                              producto.nombre,
                            ),
                            onPressed: alAgregar,
                            iconSize: 18,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                              width: 32,
                              height: 32,
                            ),
                            icon: const Icon(Icons.add_rounded),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
