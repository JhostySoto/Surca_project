import 'package:flutter/material.dart';

import '../../data/almacen_productores.dart';
import '../../data/carrito.dart';
import '../../data/entrega_ejemplo.dart' show costoEnvioSimuladoCentavos;
import '../imagen_producto.dart';
import 'comunes.dart';
import '../../l10n/traductor.dart';

/// Carrito en computadora: los productos por productor a la izquierda y el
/// resumen de la compra a la derecha. El envío es simulado.
class CarritoAmplio extends StatelessWidget {
  const CarritoAmplio({
    super.key,
    required this.carrito,
    required this.disponibles,
    required this.enviando,
    required this.alPedir,
  });

  final Carrito carrito;
  final int Function(LineaCarrito) disponibles;
  final bool enviando;
  final VoidCallback alPedir;

  @override
  Widget build(BuildContext context) {
    final grupos = <String, List<LineaCarrito>>{};
    for (final linea in carrito.lineas) {
      grupos.putIfAbsent(linea.producto.productor, () => []).add(linea);
    }
    final cuantos = carrito.lineas.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 20, 32, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MigasYTitulo(
                  migas: 'Catálogo  /  Mi carrito'.tr,
                  titulo: 'Mi carrito de compras ({0} {1})'.trCon([
                    cuantos,
                    cuantos == 1 ? 'producto' : 'productos',
                  ]),
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final MapEntry(:key, :value) in grupos.entries)
                            ..._grupo(context, key, value),
                        ],
                      ),
                    ),
                    const SizedBox(width: 28),
                    Expanded(child: _resumen(context, grupos.length)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _grupo(
    BuildContext context,
    String productor,
    List<LineaCarrito> lineas,
  ) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final origen = AlmacenProductores.instancia.porNombre(productor)?.origen;
    return [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: cajaAmplia(context),
        child: Row(
          children: [
            Icon(Icons.storefront_rounded, color: colores.secondary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                origen == null
                    ? productor
                    : '{0} · {1} (simulado)'.trCon([productor, origen]),
                style: tema.titleMedium!.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colores.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      for (final linea in lineas) ...[
        _linea(context, linea),
        const SizedBox(height: 10),
      ],
      const SizedBox(height: 8),
    ];
  }

  Widget _linea(BuildContext context, LineaCarrito linea) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final producto = linea.producto;
    final quedan = disponibles(linea);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cajaAmplia(context),
      child: Row(
        children: [
          ImagenProducto(
            ruta: producto.imagen,
            nombre: producto.nombre,
            ancho: 76,
            alto: 76,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${producto.nombre.tr} (${producto.categoria.etiqueta})',
                  style: tema.titleMedium!.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: colores.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '{0} por {1}'.trCon([
                    dinero(producto.precioCentavos),
                    producto.unidad.tr,
                  ]),
                  style: tema.bodyMedium!.copyWith(color: colores.secondary),
                ),
              ],
            ),
          ),
          Container(
            decoration: ShapeDecoration(
              shape: StadiumBorder(
                side: BorderSide(color: colores.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Quitar uno de {0}'.trCon([producto.nombre]),
                  onPressed: enviando || linea.cantidad <= 1
                      ? null
                      : () => carrito.restar(producto.id),
                  icon: const Icon(Icons.remove_rounded),
                ),
                SizedBox(
                  width: 34,
                  child: Text(
                    '${linea.cantidad}',
                    textAlign: TextAlign.center,
                    style: tema.titleMedium!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Sumar uno de {0}'.trCon([producto.nombre]),
                  onPressed: enviando || linea.cantidad >= quedan
                      ? null
                      : () => carrito.agregar(producto, disponibles: quedan),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 100,
            child: Text(
              dinero(linea.totalCentavos),
              textAlign: TextAlign.end,
              style: tema.titleLarge!.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: colores.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Eliminar {0}'.trCon([producto.nombre]),
            color: colores.secondary,
            onPressed: enviando ? null : () => carrito.quitar(producto.id),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }

  Widget _resumen(BuildContext context, int productores) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final cuantos = carrito.lineas.length;
    Widget fila(String texto, int centavos) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: const TextStyle(fontSize: 16))),
          Text(
            dinero(centavos),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: cajaAmplia(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Resumen de compra'.tr,
            style: tema.titleLarge!.copyWith(
              fontWeight: FontWeight.w700,
              color: colores.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          fila(
            'Subtotal ({0} {1})'.trCon([
              cuantos,
              cuantos == 1 ? 'producto' : 'productos',
            ]),
            carrito.totalCentavos,
          ),
          fila('Costo de envío (simulado)'.tr, costoEnvioSimuladoCentavos),
          Divider(height: 24, color: colores.outlineVariant),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total a pagar'.tr,
                  style: tema.titleMedium!.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                dinero(carrito.totalCentavos + costoEnvioSimuladoCentavos),
                style: tema.headlineSmall!.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: colores.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (enviando)
            const SizedBox(
              height: 52,
              child: Center(child: CircularProgressIndicator()),
            )
          else
            FilledButton.icon(
              onPressed: alPedir,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text('Hacer pedido'.tr),
            ),
          const SizedBox(height: 10),
          Text(
            'Pagas al recibir. No se cobra desde la app.'.tr,
            textAlign: TextAlign.center,
            style: tema.bodySmall!.copyWith(color: colores.secondary),
          ),
          if (productores > 1) ...[
            Divider(height: 24, color: colores.outlineVariant),
            Text(
              'Tu compra es a {0} productores. Cada uno confirma su parte.'
                  .trCon([productores]),
              style: tema.bodyMedium!.copyWith(color: colores.secondary),
            ),
          ],
        ],
      ),
    );
  }
}
