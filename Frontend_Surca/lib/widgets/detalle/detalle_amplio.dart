import 'package:flutter/material.dart';

import '../../data/almacen_productores.dart';
import '../../data/carrito.dart' show dinero;
import '../../models/producto.dart';
import '../../tema/tema_app.dart';
import '../imagen_producto.dart';
import '../amplio/comunes.dart';
import '../productor/fondo_acuarela.dart';
import '../../l10n/traductor.dart';

/// Detalle del producto en una ventana de computadora: ruta arriba, la foto y
/// el productor a la izquierda y, a la derecha, la tarjeta para pedir.
///
/// No guarda nada: los datos y las acciones llegan de la pantalla del detalle.
class DetalleAmplio extends StatelessWidget {
  const DetalleAmplio({
    super.key,
    required this.producto,
    required this.opcion,
    required this.cantidad,
    required this.disponibles,
    required this.enviando,
    required this.alFavorito,
    required this.alCompartir,
    required this.alElegirOpcion,
    required this.alCambiarCantidad,
    required this.alPedir,
    this.alAgregarCarrito,
    this.barra,
  });

  final Producto producto;
  final Producto opcion;
  final int cantidad;
  final int disponibles;
  final bool enviando;
  final VoidCallback alFavorito;
  final VoidCallback alCompartir;
  final ValueChanged<Producto> alElegirOpcion;
  final ValueChanged<int> alCambiarCantidad;
  final VoidCallback alPedir;
  final VoidCallback? alAgregarCarrito;

  /// La barra de arriba del catálogo.
  final Widget? barra;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?barra,
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const FondoAcuarela(astroArriba: 28, astroDerecha: 26),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1160),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (barra != null) ...[
                              const FlechaVolver(),
                              const SizedBox(width: 8),
                            ],
                            Expanded(child: _ruta(context)),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 10,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _foto(),
                                  const SizedBox(height: 20),
                                  _productor(context),
                                ],
                              ),
                            ),
                            const SizedBox(width: 28),
                            Expanded(flex: 10, child: _tarjeta(context)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Color _blanco(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return colores.brightness == Brightness.light
        ? ColoresMarca.blanco
        : colores.surfaceContainerLow;
  }

  static BoxDecoration _caja(BuildContext context) => BoxDecoration(
    color: _blanco(context),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    boxShadow: const [
      BoxShadow(
        color: ColoresMarca.sombraSuave,
        blurRadius: 14,
        offset: Offset(0, 5),
      ),
    ],
  );

  Widget _ruta(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final estilo = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: colores.secondary);
    return Text.rich(
      TextSpan(
        style: estilo,
        children: [
          TextSpan(
            text: 'Catálogo  /  {0}  /  '.trCon([producto.categoria.etiqueta]),
          ),
          TextSpan(
            text: producto.nombre.tr,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colores.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _foto() => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: ImagenProducto(
      ruta: producto.imagen,
      nombre: producto.nombre,
      ancho: double.infinity,
      alto: 420,
    ),
  );

  Widget _productor(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final origen = AlmacenProductores.instancia
        .porNombre(producto.productor)
        ?.origen;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _caja(context),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: colores.primaryContainer.withValues(alpha: 0.55),
            child: Icon(
              Icons.agriculture_rounded,
              size: 28,
              color: colores.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Producido por'.tr,
                  style: tema.bodyMedium!.copyWith(color: colores.secondary),
                ),
                Text(
                  producto.productor,
                  style: tema.titleLarge!.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: colores.onSurface,
                  ),
                ),
                if (origen != null)
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 18,
                        color: colores.secondary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '{0} (dato simulado)'.trCon([origen]),
                          style: tema.bodyMedium!.copyWith(
                            color: colores.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjeta(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final agotado = disponibles <= 0;
    final cuerpo = tema.bodyLarge!.copyWith(
      fontSize: 16,
      height: 1.45,
      color: colores.onSurface,
    );
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _caja(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: colores.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '{0} · Fresco de Loja'.trCon([producto.categoria.etiqueta]),
              style: tema.bodyMedium!.copyWith(color: colores.onSurface),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            producto.nombre.tr,
            style: tema.headlineMedium!.copyWith(
              fontFamily: 'NotoSerif',
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: dinero(opcion.precioCentavos),
                        style: tema.headlineMedium!.copyWith(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: colores.secondary,
                        ),
                      ),
                      TextSpan(
                        text: '  por {0}'.trCon([opcion.unidad.tr]),
                        style: cuerpo.copyWith(color: colores.secondary),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton.outlined(
                tooltip: producto.esFavorito
                    ? 'Quitar de favoritos'.tr
                    : 'Marcar como favorito'.tr,
                color: colores.secondary,
                onPressed: alFavorito,
                icon: Icon(
                  producto.esFavorito
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Compartir'.tr,
                color: colores.secondary,
                onPressed: alCompartir,
                icon: const Icon(Icons.share_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(producto.descripcion.tr, style: cuerpo),
          if (producto.opciones.length > 1) ...[
            const SizedBox(height: 18),
            Text(
              'Pedir por'.tr,
              style: cuerpo.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final (i, o) in producto.opciones.indexed) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(child: _botonOpcion(context, o)),
                ],
              ],
            ),
          ],
          const SizedBox(height: 14),
          Text(
            agotado ? 'Agotado'.tr : 'Disponibles: {0}'.trCon([disponibles]),
            style: cuerpo.copyWith(fontSize: 15),
          ),
          if (!agotado) ...[
            const SizedBox(height: 14),
            _cantidadYTotal(context),
            const SizedBox(height: 14),
            _botones(context),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              for (final texto in [
                'Directo del productor'.tr,
                'Pagas al recibir (simulado)'.tr,
                'Datos de demostración'.tr,
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_rounded, size: 18, color: colores.primary),
                    const SizedBox(width: 4),
                    Text(
                      texto,
                      style: tema.bodyMedium!.copyWith(
                        color: colores.secondary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _botonOpcion(BuildContext context, Producto o) {
    final colores = Theme.of(context).colorScheme;
    final elegida = o.id == opcion.id;
    final color = elegida ? colores.onPrimary : colores.onSurface;
    return Semantics(
      button: true,
      selected: elegida,
      child: Material(
        color: elegida ? colores.primary : _blanco(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: elegida ? colores.primary : colores.outlineVariant,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => alElegirOpcion(o),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Por {0} · {1}'.trCon([
                      o.unidad.tr,
                      dinero(o.precioCentavos),
                    ]),
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                if (elegida) Icon(Icons.check_rounded, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cantidadYTotal(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colores.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.outlineVariant),
      ),
      child: Row(
        children: [
          IconButton.filledTonal(
            tooltip: 'Quitar una unidad'.tr,
            onPressed: cantidad > 1 && !enviando
                ? () => alCambiarCantidad(-1)
                : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          SizedBox(
            width: 56,
            child: Text(
              '$cantidad',
              key: const Key('cantidad'),
              textAlign: TextAlign.center,
              style: tema.headlineSmall,
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Agregar una unidad'.tr,
            onPressed: cantidad < disponibles && !enviando
                ? () => alCambiarCantidad(1)
                : null,
            icon: const Icon(Icons.add_rounded),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                'Total {0}'.trCon([dinero(opcion.precioCentavos * cantidad)]),
                style: tema.titleLarge!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _botones(BuildContext context) {
    if (enviando) {
      return const SizedBox(
        height: 52,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    const letra = TextStyle(fontSize: 17, fontWeight: FontWeight.w700);
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: FilledButton.icon(
            onPressed: alPedir,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 52),
              shape: forma,
              textStyle: letra,
            ),
            icon: const Icon(Icons.shopping_basket_outlined),
            label: Text('Hacer pedido'.tr),
          ),
        ),
        if (alAgregarCarrito != null) ...[
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: OutlinedButton(
              onPressed: alAgregarCarrito,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 52),
                shape: forma,
                textStyle: letra,
              ),
              child: Text('Agregar al carrito'.tr),
            ),
          ),
        ],
      ],
    );
  }
}
