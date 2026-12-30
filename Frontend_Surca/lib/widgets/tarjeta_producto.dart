import 'package:flutter/material.dart';

import '../l10n/traductor.dart';
import '../data/carrito.dart';
import '../l10n/textos.dart';
import '../models/producto.dart';
import '../tema/tema_app.dart';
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
    final borde = BorderRadius.circular(16);
    // En el teléfono todo es más chico, con la misma distribución que en la
    // computadora: el precio y la unidad en una sola línea.
    final chica = _enTelefono(context);
    return Material(
      color: colores.surfaceContainerLow,
      elevation: 1,
      shadowColor: ColoresMarca.sombraSuave,
      shape: RoundedRectangleBorder(
        borderRadius: borde,
        side: BorderSide(color: _colorBorde(colores), width: 1.2),
      ),
      child: InkWell(
        borderRadius: borde,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(chica ? 7 : 10),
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
                      top: chica ? 6 : 8,
                      right: chica ? 6 : 8,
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
              SizedBox(height: chica ? 7 : 10),
              Text(
                producto.nombre.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: texto.titleMedium!.copyWith(
                  fontSize: chica ? 14.5 : 19,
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
                  fontSize: chica ? 11 : 14,
                  height: 1.3,
                  color: colores.onSurface.withValues(alpha: 0.65),
                ),
              ),
              SizedBox(height: chica ? 2 : 6),
              Row(
                children: [
                  Expanded(child: _Precio(producto: producto)),
                  if (alAgregar != null)
                    IconButton.filled(
                      tooltip: context.textos.agregarAlCarrito(producto.nombre),
                      onPressed: alAgregar,
                      // Círculo chico; el área para tocar sigue siendo amplia.
                      iconSize: chica ? 18 : 20,
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints.tightFor(
                        width: chica ? 30 : 34,
                        height: chica ? 30 : 34,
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

bool _enTelefono(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 600;

/// Borde dorado en modo claro; en oscuro, el de siempre.
Color _colorBorde(ColorScheme colores) => colores.brightness == Brightness.light
    ? ColoresMarca.dorado
    : colores.outlineVariant;

/// Precio y unidad. En el teléfono y en las tarjetas anchas van en la misma
/// línea; en una tarjeta angosta de computadora la unidad baja.
class _Precio extends StatelessWidget {
  const _Precio({required this.producto});

  final Producto producto;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final chica = _enTelefono(context);
    // Solo se achica si la persona usa letra muy grande.
    final precio = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        dinero(producto.precioCentavos),
        style: texto.titleMedium!.copyWith(
          fontSize: 21,
          height: 1.15,
          fontWeight: FontWeight.w800,
          color: colores.primary,
        ),
      ),
    );
    final unidad = Text(
      '/ ${context.textos.unidadDeVenta(producto.unidad)}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: texto.bodyMedium!.copyWith(
        fontSize: chica ? 11 : 14,
        height: 1.15,
        color: colores.onSurface.withValues(alpha: 0.65),
      ),
    );
    if (chica) {
      // Si no alcanza el ancho, se achican juntos en vez de cortarse.
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              dinero(producto.precioCentavos),
              style: texto.titleMedium!.copyWith(
                fontSize: 16,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: colores.primary,
              ),
            ),
            const SizedBox(width: 3),
            unidad,
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, espacio) => espacio.maxWidth >= 170
          ? Row(
              children: [
                precio,
                const SizedBox(width: 5),
                Flexible(child: unidad),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [precio, unidad],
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
    final chica = _enTelefono(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: chica ? 8 : 10,
        vertical: chica ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: colores.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _colorBorde(colores)),
      ),
      child: Text(
        texto,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
          fontSize: chica ? 10.5 : 13,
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
    final borde = BorderRadius.circular(16);
    return Material(
      color: colores.surfaceContainerLow,
      elevation: 1,
      shadowColor: ColoresMarca.sombraSuave,
      shape: RoundedRectangleBorder(
        borderRadius: borde,
        side: BorderSide(color: _colorBorde(colores), width: 1.2),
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
                      producto.nombre.tr,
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
                              producto.nombre.tr,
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
