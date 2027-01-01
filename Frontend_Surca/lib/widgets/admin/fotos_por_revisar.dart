import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../data/api_simulada.dart';
import '../../data/fotos.dart';
import '../../l10n/traductor.dart';
import '../aviso_flotante.dart';
import 'datos_admin.dart';
import 'piezas_admin.dart';

/// Las fotos que la revisión automática marcó como sospechosas, para
/// aprobarlas, rechazarlas o bloquear al productor.
class FotosPorRevisar extends StatefulWidget {
  const FotosPorRevisar({
    super.key,
    required this.api,
    required this.alertas,
    required this.alCambiar,
  });

  final ApiAdmin api;
  final List<Fila> alertas;

  /// Se llama tras cada decisión, para que el panel pida los datos de nuevo.
  final Future<void> Function() alCambiar;

  @override
  State<FotosPorRevisar> createState() => _FotosPorRevisarState();
}

class _FotosPorRevisarState extends State<FotosPorRevisar> {
  late var _alertas = [...widget.alertas];

  @override
  void didUpdateWidget(FotosPorRevisar anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.alertas != widget.alertas) _alertas = [...widget.alertas];
  }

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
    if (_alertas.isEmpty) return Text('No hay fotos por revisar.'.tr);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Fotos por revisar ({0})'.trCon([_alertas.length]),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        CajasAdmin(
          ancho: 280,
          hijos: [for (final a in _alertas) _alerta(context, a)],
        ),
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
      width: double.infinity,
      height: 180,
      fit: BoxFit.cover,
    );
    if (!visible) {
      foto = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: foto,
      );
    }
    return TarjetaAdmin(
      franja: rojo,
      relleno: const EdgeInsets.all(12),
      child: Column(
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
                        size: 30,
                        color: colores.onSurface,
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${a['producto']}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          Text('${a['productor']}', style: letraTenue(context, 12.5)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Pastilla(
                switch (a['motivo']) {
                  'violencia' => 'Posible violencia'.tr,
                  'sexual' => 'Posible contenido sexual'.tr,
                  _ => 'No se pudo revisar'.tr,
                },
                fondo: rojo.withValues(alpha: 0.12),
                letra: rojo,
              ),
              if (a['motivo'] != 'sin_revisar')
                Text(
                  'Sospecha: {0} %'.trCon([a['puntaje']]),
                  style: letraTenue(context),
                ),
            ],
          ),
          const SizedBox(height: 12),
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

/// Tarjetas en columnas: tantas como quepan sin bajar de [ancho].
class CajasAdmin extends StatelessWidget {
  const CajasAdmin({super.key, required this.ancho, required this.hijos});

  final double ancho;
  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, medidas) {
      const hueco = 12.0;
      final columnas = ((medidas.maxWidth + hueco) / (ancho + hueco))
          .floor()
          .clamp(1, 4);
      final cada = (medidas.maxWidth - hueco * (columnas - 1)) / columnas;
      return Wrap(
        spacing: hueco,
        runSpacing: hueco,
        children: [for (final h in hijos) SizedBox(width: cada, child: h)],
      );
    },
  );
}
