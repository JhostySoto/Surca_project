import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../data/api_simulada.dart';
import '../../data/fotos.dart';
import '../../l10n/traductor.dart';
import '../aviso_flotante.dart';
import 'datos_admin.dart';
import 'piezas_admin.dart';

/// Lo que se abre desde la campana: las fotos que la revisión automática marcó
/// como sospechosas y los pedidos sin respuesta.
class PanelNotificaciones extends StatefulWidget {
  const PanelNotificaciones({
    super.key,
    required this.api,
    required this.alertas,
    required this.porAtender,
    required this.alVerPedidos,
    required this.alCambiar,
  });

  final ApiAdmin api;
  final List<Fila> alertas;
  final int porAtender;
  final VoidCallback alVerPedidos;

  /// Se llama tras cada decisión, para que el panel pida los datos de nuevo.
  final Future<void> Function() alCambiar;

  @override
  State<PanelNotificaciones> createState() => _PanelNotificacionesState();
}

class _PanelNotificacionesState extends State<PanelNotificaciones> {
  late final _alertas = [...widget.alertas];

  /// Las fotos salen borrosas hasta que el administrador pide verlas.
  final _visibles = <String>{};
  String? _ocupada;

  Future<void> _decidir(Fila alerta, DecisionFoto decision) async {
    final id = alerta['id'] as String;
    final capa = Overlay.of(context, rootOverlay: true);
    setState(() => _ocupada = id);
    try {
      await widget.api.resolverAlerta(id, decision);
      if (!mounted) return;
      setState(() => _alertas.removeWhere((a) => a['id'] == id));
      mostrarAvisoEn(capa, switch (decision) {
        DecisionFoto.aprobar => 'Foto aprobada'.tr,
        DecisionFoto.rechazar => 'Foto rechazada'.tr,
        DecisionFoto.bloquear => 'Productor bloqueado'.tr,
      });
      await widget.alCambiar();
    } on ApiException catch (e) {
      mostrarAvisoEn(capa, e.mensaje, tipo: TipoAviso.error);
    } finally {
      if (mounted) setState(() => _ocupada = null);
    }
  }

  Future<void> _bloquear(Fila alerta) async {
    final seguro = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Bloquear a {0}?'.trCon([alerta['productor']])),
        content: Text(
          'La foto se rechaza y su cuenta queda desactivada. Puedes '
                  'reactivarla en Usuarios.'
              .tr,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancelar'.tr),
          ),
          FilledButton(
            key: const Key('confirmar_bloqueo'),
            style: FilledButton.styleFrom(
              backgroundColor: rojoAdmin(context),
              foregroundColor: Theme.of(context).colorScheme.surface,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Bloquear'.tr),
          ),
        ],
      ),
    );
    if (seguro == true && mounted) {
      await _decidir(alerta, DecisionFoto.bloquear);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        Text('Notificaciones'.tr, style: letraTitulo(context, 19)),
        if (widget.api.simulada) ...[
          const SizedBox(height: 4),
          Text(
            'Ejemplo simulado: la IA todavía no revisa las fotos.'.tr,
            style: letraTenue(context),
          ),
        ],
        const SizedBox(height: 12),
        if (widget.porAtender > 0) ...[
          TarjetaAdmin(
            relleno: EdgeInsets.zero,
            child: Material(
              type: MaterialType.transparency,
              child: ListTile(
                key: const Key('aviso_pedidos'),
                leading: Icon(
                  Icons.receipt_long_outlined,
                  color: colores.primary,
                ),
                title: Text(
                  '{0} por atender'.trCon([widget.porAtender]),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('Pedidos sin respuesta'.tr),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: widget.alVerPedidos,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (_alertas.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('No hay fotos por revisar.'.tr),
          )
        else ...[
          Text(
            'Fotos por revisar ({0})'.trCon([_alertas.length]),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final a in _alertas)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _alerta(context, a),
            ),
        ],
      ],
    );
  }

  Widget _alerta(BuildContext context, Fila a) {
    final colores = Theme.of(context).colorScheme;
    final id = a['id'] as String;
    final visible = _visibles.contains(id);
    final libre = _ocupada == null;
    final rojo = rojoAdmin(context);
    Widget foto = Image(
      image: imagenDeProducto(a['imagen'] as String),
      width: 76,
      height: 76,
      fit: BoxFit.cover,
    );
    if (!visible) {
      foto = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
        child: foto,
      );
    }
    return TarjetaAdmin(
      franja: rojo,
      relleno: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                button: true,
                label: visible ? 'Ocultar foto'.tr : 'Ver foto'.tr,
                child: InkWell(
                  key: Key('ver_foto_$id'),
                  onTap: () => setState(
                    () => visible ? _visibles.remove(id) : _visibles.add(id),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        foto,
                        if (!visible)
                          Icon(
                            Icons.visibility_off_outlined,
                            color: colores.onSurface,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${a['producto']}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text('${a['productor']}', style: letraTenue(context, 12.5)),
                    const SizedBox(height: 6),
                    Pastilla(
                      switch (a['motivo']) {
                        'violencia' => 'Posible violencia'.tr,
                        'sexual' => 'Posible contenido sexual'.tr,
                        _ => 'No se pudo revisar'.tr,
                      },
                      fondo: rojo.withValues(alpha: 0.12),
                      letra: rojo,
                    ),
                    if (a['motivo'] != 'sin_revisar') ...[
                      const SizedBox(height: 4),
                      Text(
                        'Sospecha: {0} %'.trCon([a['puntaje']]),
                        style: letraTenue(context),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              BotonBorde(
                key: Key('aprobar_$id'),
                compacto: true,
                texto: 'Aprobar'.tr,
                icono: Icons.check_rounded,
                alPulsar: libre
                    ? () => _decidir(a, DecisionFoto.aprobar)
                    : null,
              ),
              BotonBorde(
                key: Key('rechazar_$id'),
                compacto: true,
                texto: 'Rechazar'.tr,
                icono: Icons.close_rounded,
                color: rojo,
                alPulsar: libre
                    ? () => _decidir(a, DecisionFoto.rechazar)
                    : null,
              ),
              BotonBorde(
                key: Key('bloquear_$id'),
                compacto: true,
                texto: 'Bloquear'.tr,
                icono: Icons.block_rounded,
                color: rojo,
                alPulsar: libre ? () => _bloquear(a) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
