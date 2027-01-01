import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../l10n/traductor.dart';
import 'datos_admin.dart';
import 'piezas_admin.dart';

/// Lo que se abre desde la campana: un aviso por cada cosa que espera al
/// administrador. Al pulsarlo se va al apartado que le corresponde.
class PanelNotificaciones extends StatelessWidget {
  const PanelNotificaciones({
    super.key,
    required this.alertas,
    required this.repartidores,
    required this.porAtender,
    required this.alVerImagenes,
    required this.alVerRepartidores,
    required this.alVerPedidos,
  });

  final List<Fila> alertas;

  /// Repartidores que esperan aprobación.
  final List<Fila> repartidores;
  final int porAtender;
  final VoidCallback alVerImagenes;
  final VoidCallback alVerRepartidores;
  final VoidCallback alVerPedidos;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final avisos = <Widget>[
      for (final r in repartidores)
        _aviso(
          context,
          clave: Key('aviso_repartidor_${r['id']}'),
          icono: Icons.two_wheeler_rounded,
          color: colores.secondary,
          titulo: 'Repartidor por aprobar'.tr,
          detalle: '${r['nombre']}',
          alPulsar: alVerRepartidores,
        ),
      for (final a in alertas)
        _aviso(
          context,
          clave: Key('aviso_foto_${a['id']}'),
          icono: Icons.image_search_rounded,
          color: rojoAdmin(context),
          titulo: 'Imagen por revisar'.tr,
          detalle: '${a['producto']} · ${a['productor']}',
          alPulsar: alVerImagenes,
        ),
      if (porAtender > 0)
        _aviso(
          context,
          clave: const Key('aviso_pedidos'),
          icono: Icons.receipt_long_outlined,
          color: colores.primary,
          titulo: '{0} por atender'.trCon([porAtender]),
          detalle: 'Pedidos sin respuesta'.tr,
          alPulsar: alVerPedidos,
        ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 6, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Notificaciones'.tr,
                  style: letraTitulo(context, 18),
                ),
              ),
              IconButton(
                tooltip: 'Cerrar'.tr,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: colores.outlineVariant),
        if (avisos.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('No tienes notificaciones.'.tr),
          )
        else
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: avisos.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, color: colores.outlineVariant),
              itemBuilder: (_, i) => avisos[i],
            ),
          ),
      ],
    );
  }

  Widget _aviso(
    BuildContext context, {
    required Key clave,
    required IconData icono,
    required Color color,
    required String titulo,
    required String detalle,
    required VoidCallback alPulsar,
  }) => ListTile(
    key: clave,
    leading: CircleAvatar(
      radius: 18,
      backgroundColor: color.withValues(alpha: 0.14),
      child: Icon(icono, size: 19, color: color),
    ),
    title: Text(
      titulo,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
    subtitle: Text(detalle, style: letraTenue(context, 12.5)),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: alPulsar,
  );
}
