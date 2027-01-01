import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../data/api_simulada.dart';
import '../../l10n/traductor.dart';

/// Lo que el administrador decidió sobre un repartidor.
typedef Decision = ({bool aprobado, String motivo});

/// Los datos y las fotos de un repartidor, para aprobarlo o rechazarlo.
class DialogoRevision extends StatefulWidget {
  const DialogoRevision({super.key, required this.api, required this.datos});

  final ApiAdmin api;
  final Fila datos;

  @override
  State<DialogoRevision> createState() => _DialogoRevisionState();
}

class _DialogoRevisionState extends State<DialogoRevision> {
  final _motivo = TextEditingController();
  late final Map<String, Future<Uint8List?>> _fotos = {
    for (final d in ['vehiculo', 'vehiculo2', if (_conMotor) 'licencia'])
      d: widget.api.documento(widget.datos['id'] as String, d),
  };

  bool get _conMotor => '${widget.datos['placa'] ?? ''}'.isNotEmpty;

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  Widget _foto(String titulo, Future<Uint8List?> foto) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        FutureBuilder<Uint8List?>(
          future: foto,
          builder: (context, respuesta) {
            if (respuesta.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            final bytes = respuesta.data;
            if (bytes == null) {
              return Text(
                respuesta.error is ApiException
                    ? (respuesta.error! as ApiException).mensaje
                    : 'Sin foto'.tr,
              );
            }
            // Se puede acercar para leer la placa.
            return SizedBox(
              height: 200,
              width: double.infinity,
              child: InteractiveViewer(
                maxScale: 5,
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            );
          },
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final d = widget.datos;
    final sinMotivo = _motivo.text.trim().length < 3;
    return AlertDialog(
      title: Text('${d['nombre']}'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DatoRepartidor(
                Icons.mail_outline_rounded,
                'Correo'.tr,
                d['correo'],
              ),
              DatoRepartidor(Icons.phone_outlined, 'Celular'.tr, d['telefono']),
              DatoRepartidor(
                Icons.badge_outlined,
                'Cédula de identidad'.tr,
                d['cedula'],
              ),
              DatoRepartidor(Icons.place_outlined, 'Cantón'.tr, d['sector']),
              DatoRepartidor(
                Icons.two_wheeler_rounded,
                'Vehículo'.tr,
                d['vehiculo'],
              ),
              if (_conMotor)
                DatoRepartidor(
                  Icons.pin_outlined,
                  'Número de placa'.tr,
                  d['placa'],
                ),
              if ('${d['revision_motivo'] ?? ''}'.isNotEmpty)
                DatoRepartidor(
                  Icons.notes_rounded,
                  'Motivo'.tr,
                  d['revision_motivo'],
                ),
              _foto('Vehículo'.tr, _fotos['vehiculo']!),
              _foto('Vehículo (otra foto)'.tr, _fotos['vehiculo2']!),
              if (_conMotor) _foto('Licencia'.tr, _fotos['licencia']!),
              const SizedBox(height: 12),
              TextField(
                key: const Key('motivo_revision'),
                controller: _motivo,
                maxLength: 200,
                decoration: InputDecoration(
                  labelText: 'Motivo (para rechazar)'.tr,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cerrar'.tr),
        ),
        OutlinedButton(
          key: const Key('rechazar_repartidor'),
          onPressed: sinMotivo
              ? null
              : () => Navigator.of(
                  context,
                ).pop<Decision>((aprobado: false, motivo: _motivo.text.trim())),
          child: Text('Rechazar'.tr),
        ),
        FilledButton(
          key: const Key('aprobar_repartidor'),
          onPressed: () =>
              Navigator.of(context).pop<Decision>((aprobado: true, motivo: '')),
          child: Text('Aprobar'.tr),
        ),
      ],
    );
  }
}

/// Un dato con su ícono: el nombre arriba, pequeño, y el valor debajo.
class DatoRepartidor extends StatelessWidget {
  const DatoRepartidor(this.icono, this.nombre, this.valor, {super.key});

  final IconData icono;
  final String nombre;
  final Object? valor;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = '${valor ?? ''}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 19, color: colores.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  style: TextStyle(
                    fontSize: 12,
                    color: colores.onSurfaceVariant,
                  ),
                ),
                Text(
                  texto.isEmpty ? '—' : texto,
                  style: const TextStyle(fontSize: 14.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
