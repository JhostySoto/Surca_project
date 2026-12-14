import 'package:flutter/material.dart';

import '../../data/carrito.dart';
import '../../models/producto.dart';
import '../imagen_producto.dart';
import '../../l10n/traductor.dart';

/// Producto del productor en su cuadrícula: foto, nombre con sus botones para
/// editar o eliminar, y el precio y lo que queda de cada presentación.
class TarjetaProductoPropio extends StatelessWidget {
  const TarjetaProductoPropio({
    super.key,
    required this.producto,
    required this.disponibles,
    required this.alEditar,
    required this.alEliminar,
  });

  final Producto producto;

  /// Lo que queda de cada forma de vender el producto (por libra, por saco...).
  final Map<Producto, int> disponibles;
  final VoidCallback alEditar;
  final VoidCallback alEliminar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final estilo = Theme.of(context).textTheme.bodyMedium!;
    final borde = BorderRadius.circular(22);
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: borde,
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ImagenProducto(
              ruta: producto.imagen,
              nombre: producto.nombre,
              ancho: double.infinity,
              alto: double.infinity,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  producto.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: estilo.copyWith(
                    fontSize: 18,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: colores.primary,
                  ),
                ),
              ),
              _BotonPequeno(
                tooltip: 'Editar {0}'.trCon([producto.nombre]),
                icono: Icons.edit_outlined,
                alPulsar: alEditar,
              ),
              const SizedBox(width: 4),
              _MenuProducto(producto: producto, alEliminar: alEliminar),
            ],
          ),
          for (final entrada in disponibles.entries) ...[
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: dinero(entrada.key.precioCentavos),
                    style: estilo.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: colores.secondary,
                    ),
                  ),
                  TextSpan(
                    text: ' por {0}'.trCon([entrada.key.unidad.tr]),
                    style: estilo.copyWith(
                      fontSize: 14,
                      color: colores.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              entrada.value > 0
                  ? 'Disponibles: {0}'.trCon([entrada.value])
                  : 'Agotado'.tr,
              style: estilo.copyWith(
                fontSize: 14,
                fontWeight: entrada.value > 0
                    ? FontWeight.w400
                    : FontWeight.w700,
                color: entrada.value > 0 ? colores.onSurface : colores.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Botón cuadrado y pequeño con borde, como el lápiz del diseño.
class _BotonPequeno extends StatelessWidget {
  const _BotonPequeno({
    required this.tooltip,
    required this.icono,
    required this.alPulsar,
  });

  final String tooltip;
  final IconData icono;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: alPulsar,
      iconSize: 17,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      style: IconButton.styleFrom(
        foregroundColor: colores.secondary,
        backgroundColor: colores.primaryContainer.withValues(alpha: 0.35),
        side: BorderSide(color: colores.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icono),
    );
  }
}

/// Los tres puntos: por ahora solo ofrece eliminar el producto.
class _MenuProducto extends StatelessWidget {
  const _MenuProducto({required this.producto, required this.alEliminar});

  final Producto producto;
  final VoidCallback alEliminar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      tooltip: 'Más opciones de {0}'.trCon([producto.nombre]),
      padding: EdgeInsets.zero,
      onSelected: (_) => alEliminar(),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'eliminar', child: Text('Eliminar producto'.tr)),
      ],
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: colores.primaryContainer.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colores.outlineVariant),
        ),
        child: Icon(
          Icons.more_horiz_rounded,
          size: 18,
          color: colores.secondary,
        ),
      ),
    );
  }
}
