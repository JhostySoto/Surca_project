import 'package:flutter/material.dart';

import '../../data/api_simulada.dart';
import '../../models/pedido.dart';
import '../../models/producto.dart';
import '../amplio/comunes.dart';
import '../catalogo/riel_catalogo.dart';
import '../acceso_prediccion.dart';
import '../carga_datos.dart';
import '../imagen_producto.dart';
import 'encabezado_productor.dart';
import '../../l10n/traductor.dart';

/// La sección Estadísticas: las ventas de la última semana, lo más vendido y
/// el acceso a la predicción de demanda. Todo sale de los pedidos confirmados
/// o entregados; sin conexión no se muestra nada de esto.
class PestanaEstadisticas extends StatelessWidget {
  const PestanaEstadisticas({
    super.key,
    required this.api,
    required this.version,
    required this.alVerPrediccion,
  });

  final ApiSimulada api;
  final int version;
  final VoidCallback alVerPrediccion;

  @override
  Widget build(BuildContext context) {
    final amplio = RielCatalogo.deComputadora(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EncabezadoProductor(
          titulo: 'Estadísticas'.tr,
          subtitulo: amplio ? 'Mira tus ventas, pedidos y productos'.tr : null,
        ),
        if (amplio)
          Expanded(child: _amplia())
        else
          Expanded(
            child: CargaDatos<List<PedidoRecibido>>(
              key: ValueKey(version),
              cargar: api.obtenerPedidosRecibidos,
              estaVacio: (pedidos) => pedidos.isEmpty,
              textoCarga: 'Calculando tus ventas…'.tr,
              tituloVacio: 'Aún no hay ventas'.tr,
              textoVacio: '',
              vacio: (_) => ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  const _TarjetaVacia(),
                  const SizedBox(height: 14),
                  AccesoPrediccion(alTocar: alVerPrediccion),
                ],
              ),
              conDatos: (context, pedidos) {
                final vendidos = [
                  for (final r in pedidos)
                    if (r.pedido.estado == EstadoPedido.confirmado ||
                        r.pedido.estado == EstadoPedido.entregado)
                      r.pedido,
                ];
                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  children: [
                    _ResumenVentas(vendidos: vendidos),
                    const SizedBox(height: 14),
                    _MasVendido(vendidos: vendidos),
                    const SizedBox(height: 14),
                    AccesoPrediccion(alTocar: alVerPrediccion),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  /// En computadora: tres cifras, el resumen de ventas y la predicción.
  Widget _amplia() {
    return CargaDatos<(List<PedidoRecibido>, List<Producto>)>(
      key: ValueKey(version),
      cargar: () async => (
        await api.obtenerPedidosRecibidos(),
        await api.obtenerMisProductos(),
      ),
      estaVacio: (_) => false,
      textoCarga: 'Calculando tus ventas…'.tr,
      tituloVacio: '',
      textoVacio: '',
      conDatos: (context, datos) {
        final (pedidos, productos) = datos;
        final vendidos = [
          for (final r in pedidos)
            if (r.pedido.estado == EstadoPedido.confirmado ||
                r.pedido.estado == EstadoPedido.entregado)
              r.pedido,
        ];
        final hoy = DateTime.now();
        final delMes = vendidos
            .where(
              (p) =>
                  p.creadoEn.year == hoy.year && p.creadoEn.month == hoy.month,
            )
            .fold(0, (suma, p) => suma + p.totalCentavos);
        final entregados = vendidos
            .where((p) => p.estado == EstadoPedido.entregado)
            .length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Row(
              children: [
                _Cifra(
                  'Ingresos del mes'.tr,
                  _dinero(delMes),
                  'Ventas confirmadas'.tr,
                ),
                const SizedBox(width: 20),
                _Cifra(
                  'Pedidos completados'.tr,
                  '$entregados',
                  'Entregados con éxito'.tr,
                ),
                const SizedBox(width: 20),
                _Cifra(
                  'Productos activos'.tr,
                  '${productos.length}',
                  'En tu catálogo'.tr,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: vendidos.isEmpty
                      ? const _ResumenVacio()
                      : _ResumenVentas(vendidos: vendidos),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: AccesoPrediccion(
                    alTocar: alVerPrediccion,
                    amplio: true,
                  ),
                ),
              ],
            ),
            if (vendidos.isNotEmpty) ...[
              const SizedBox(height: 20),
              _MasVendido(vendidos: vendidos),
            ],
          ],
        );
      },
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra(this.titulo, this.valor, this.detalle);

  final String titulo;
  final String valor;
  final String detalle;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: cajaAmplia(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colores.secondary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              valor,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: colores.primary,
              ),
            ),
            Text(
              detalle,
              style: TextStyle(fontSize: 13, color: colores.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResumenVacio extends StatelessWidget {
  const _ResumenVacio();

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 230),
      padding: const EdgeInsets.all(20),
      decoration: cajaAmplia(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Resumen de ventas'.tr,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colores.outlineVariant),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.shopping_basket_outlined,
                  size: 40,
                  color: colores.secondary,
                ),
                const SizedBox(height: 8),
                Text(
                  'Todavía no tienes ventas.'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colores.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Cuando confirmes un pedido, aquí verás cuánto vendiste.'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: colores.secondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Fondo blanco con borde, como las demás tarjetas.
class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.hijo});

  final Widget hijo;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: hijo,
    );
  }
}

class _TarjetaVacia extends StatelessWidget {
  const _TarjetaVacia();

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return _Tarjeta(
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen de ventas'.tr,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Todavía no tienes ventas. Cuando confirmes un pedido, aquí verás '
                    'cuánto vendiste.'
                .tr,
            style: TextStyle(
              fontSize: 16,
              height: 1.35,
              color: colores.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Total vendido en los últimos siete días y una barra por día.
class _ResumenVentas extends StatelessWidget {
  const _ResumenVentas({required this.vendidos});

  final List<Pedido> vendidos;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final hoy = DateTime.now();
    final inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);
    // De hace seis días a hoy.
    final dias = [
      for (var i = 6; i >= 0; i--) inicioHoy.subtract(Duration(days: i)),
    ];
    final porDia = [
      for (final dia in dias)
        vendidos
            .where(
              (p) =>
                  p.creadoEn.year == dia.year &&
                  p.creadoEn.month == dia.month &&
                  p.creadoEn.day == dia.day,
            )
            .fold(0, (suma, p) => suma + p.totalCentavos),
    ];
    final total = porDia.fold(0, (suma, c) => suma + c);
    final mayor = porDia.fold(0, (m, c) => c > m ? c : m);
    const letras = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    return _Tarjeta(
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen de ventas'.tr,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: _dinero(total),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: colores.primary,
                  ),
                ),
                TextSpan(
                  text: ' esta semana'.tr,
                  style: TextStyle(fontSize: 16, color: colores.secondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Semantics(
            label: 'Ventas de los últimos siete días'.tr,
            child: SizedBox(
              height: 110,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < dias.length; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: FractionallySizedBox(
                              heightFactor: mayor == 0
                                  ? 0.04
                                  : (porDia[i] / mayor).clamp(0.04, 1.0),
                              child: Container(
                                width: 16,
                                decoration: BoxDecoration(
                                  color: i == dias.length - 1
                                      ? colores.primary
                                      : colores.primaryContainer,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            letras[dias[i].weekday - 1],
                            style: TextStyle(
                              fontSize: 13,
                              color: colores.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _dinero(int centavos) =>
    '\$${(centavos / 100).toStringAsFixed(2).replaceAll('.', ',')}';

/// El producto del que más unidades se vendieron.
class _MasVendido extends StatelessWidget {
  const _MasVendido({required this.vendidos});

  final List<Pedido> vendidos;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final unidades = <String, int>{};
    final ejemplo = <String, Pedido>{};
    for (final p in vendidos) {
      unidades[p.producto] = (unidades[p.producto] ?? 0) + p.cantidad;
      ejemplo.putIfAbsent(p.producto, () => p);
    }
    final ranking = unidades.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return _Tarjeta(
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lo más vendido'.tr,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
          const SizedBox(height: 10),
          if (ranking.isEmpty)
            Text(
              'Cuando confirmes pedidos, verás cuál producto sale más.'.tr,
              style: TextStyle(
                fontSize: 16,
                height: 1.35,
                color: colores.secondary,
              ),
            )
          else
            Row(
              children: [
                ImagenProducto(
                  ruta: ejemplo[ranking.first.key]!.imagen,
                  nombre: ranking.first.key,
                  ancho: 64,
                  alto: 64,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ranking.first.key,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: colores.primary,
                        ),
                      ),
                      Text(
                        '{0} {1} vendidas'.trCon([
                          ranking.first.value,
                          ejemplo[ranking.first.key]!.unidad.tr,
                        ]),
                        style: TextStyle(
                          fontSize: 16,
                          color: colores.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
