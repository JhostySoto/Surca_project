import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../l10n/traductor.dart';
import 'datos_admin.dart';
import 'estrellas_admin.dart';
import 'fotos_por_revisar.dart';
import 'piezas_admin.dart';
import 'revision_admin.dart';
import 'vistas_admin.dart';

String _localDe(Fila u) =>
    '${(u['local'] as Map?)?['nombre_local'] ?? u['nombre']}';

/// Los productores en tarjetas. Al pulsar una se abre su perfil.
class VistaProductores extends StatelessWidget {
  const VistaProductores({
    super.key,
    required this.productores,
    required this.productos,
    required this.pedidos,
    required this.alAbrir,
    this.cabeza,
  });

  final List<Fila> pedidos;

  final List<Fila> productores;
  final List<Fila> productos;
  final ValueChanged<Fila> alAbrir;
  final Widget? cabeza;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(16),
    children: [
      ?cabeza,
      Text(
        'Productores ({0})'.trCon([productores.length]),
        style: letraTitulo(context, 18),
      ),
      const SizedBox(height: 12),
      if (productores.isEmpty)
        Text('No hay productores'.tr)
      else
        CajasAdmin(
          ancho: 300,
          hijos: [for (final u in productores) _tarjeta(context, u)],
        ),
    ],
  );

  Widget _tarjeta(BuildContext context, Fila u) {
    final colores = Theme.of(context).colorScheme;
    final local = u['local'] as Map?;
    final cuantos = productos.where((p) => p['productor_id'] == u['id']).length;
    final suyos = pedidos.where((p) => p['productor_id'] == u['id']);
    final porAtender = suyos.where((p) => p['estado'] == 'enviado').length;
    return TarjetaAdmin(
      franja: colores.secondary,
      relleno: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: Key('productor_${u['id']}'),
          onTap: () => alAbrir(u),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: colores.secondary.withValues(alpha: 0.15),
                  child: Icon(
                    Icons.agriculture_outlined,
                    color: colores.secondary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _localDe(u),
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text('${u['nombre']}', style: letraTenue(context, 12.5)),
                      if (local != null)
                        Text(
                          '${local['tipo']} · ${local['origen']}',
                          style: letraTenue(context, 12.5),
                        ),
                      const SizedBox(height: 4),
                      EstrellasAdmin(u),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Pastilla.neutra(
                            context,
                            'Productos: {0}'.trCon([cuantos]),
                          ),
                          Pastilla.neutra(
                            context,
                            'Pedidos: {0}'.trCon([suyos.length]),
                          ),
                          if (porAtender > 0)
                            Pastilla(
                              '{0} por atender'.trCon([porAtender]),
                              fondo: colores.secondary.withValues(alpha: 0.18),
                              letra: colores.secondary,
                            ),
                          if (u['activo'] != true)
                            Pastilla(
                              'Desactivada'.tr,
                              fondo: rojoAdmin(context).withValues(alpha: 0.12),
                              letra: rojoAdmin(context),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// El perfil de un productor y, debajo, los productos que vende.
class PerfilProductor extends StatelessWidget {
  const PerfilProductor({
    super.key,
    required this.productor,
    required this.productos,
    required this.pedidos,
    required this.pestana,
    required this.alElegirPestana,
    required this.alVolver,
    required this.alCambiarCuenta,
    required this.alCambiarProducto,
    this.cabeza,
  });

  final Fila productor;

  /// Solo los de este productor.
  final List<Fila> productos;

  /// Los pedidos que le han hecho.
  final List<Fila> pedidos;

  /// 0 muestra sus productos y 1 sus pedidos.
  final int pestana;
  final ValueChanged<int> alElegirPestana;
  final VoidCallback alVolver;
  final ValueChanged<Fila> alCambiarCuenta;
  final ValueChanged<Fila> alCambiarProducto;
  final Widget? cabeza;

  @override
  Widget build(BuildContext context) {
    final u = productor;
    final colores = Theme.of(context).colorScheme;
    final local = u['local'] as Map?;
    final activo = u['activo'] == true;
    final arriba = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ?cabeza,
        TextButton.icon(
          key: const Key('volver_productores'),
          onPressed: alVolver,
          icon: const Icon(Icons.arrow_back_rounded),
          label: Text('Productores'.tr),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: TarjetaAdmin(
            franja: colores.secondary,
            relleno: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_localDe(u), style: letraTitulo(context, 22)),
                const SizedBox(height: 6),
                EstrellasAdmin(u, tamano: 20),
                const SizedBox(height: 16),
                CajasAdmin(
                  ancho: 240,
                  hijos: [
                    DatoRepartidor(
                      Icons.person_outline_rounded,
                      'Productor'.tr,
                      u['nombre'],
                    ),
                    DatoRepartidor(
                      Icons.mail_outline_rounded,
                      'Correo'.tr,
                      u['correo'],
                    ),
                    DatoRepartidor(
                      Icons.storefront_outlined,
                      'Tipo de local'.tr,
                      local?['tipo'],
                    ),
                    DatoRepartidor(
                      Icons.place_outlined,
                      'Origen'.tr,
                      local?['origen'],
                    ),
                    DatoRepartidor(
                      Icons.event_outlined,
                      'Registrado'.tr,
                      fechaCorta(u['creado_en']),
                    ),
                  ],
                ),
                if ('${local?['historia'] ?? ''}'.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  DatoRepartidor(
                    Icons.notes_rounded,
                    'Historia'.tr,
                    local?['historia'],
                  ),
                ],
                BotonBorde(
                  compacto: true,
                  texto: activo ? 'Desactivar'.tr : 'Reactivar'.tr,
                  icono: activo
                      ? Icons.block_rounded
                      : Icons.check_circle_outline,
                  color: activo ? rojoAdmin(context) : colores.primary,
                  alPulsar: () => alCambiarCuenta(u),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: 0,
              icon: const Icon(Icons.storefront_outlined),
              label: Text('Productos'.tr, key: const Key('pestana_productos')),
            ),
            ButtonSegment(
              value: 1,
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text('Pedidos'.tr, key: const Key('pestana_pedidos')),
            ),
          ],
          selected: {pestana},
          onSelectionChanged: (s) => alElegirPestana(s.first),
        ),
        const SizedBox(height: 14),
        Text(
          pestana == 0
              ? 'Productos que vende ({0})'.trCon([productos.length])
              : 'Pedidos que le han hecho ({0})'.trCon([pedidos.length]),
          style: letraTitulo(context, 18),
        ),
        const SizedBox(height: 10),
      ],
    );
    return pestana == 0
        ? VistaProductos(
            productos: productos,
            alCambiar: alCambiarProducto,
            cabeza: arriba,
          )
        : VistaPedidos(
            key: ValueKey(u['id']),
            pedidos: pedidos,
            cabeza: arriba,
          );
  }
}
