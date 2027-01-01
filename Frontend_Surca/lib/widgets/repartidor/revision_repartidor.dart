import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/nube/nube.dart';
import '../../data/api_simulada.dart';
import '../../data/reparto_en_nube.dart';
import '../../l10n/traductor.dart';
import '../aviso_flotante.dart';
import '../boton_salir.dart';
import '../formulario_cuenta.dart';
import '../tarjeta_espera.dart';
import 'colores_registro.dart';
import 'foto_documento.dart';
import 'vehiculo_repartidor.dart';

/// Lo que ve el repartidor mientras el administrador no lo aprueba.
class RevisionPendiente extends StatefulWidget {
  const RevisionPendiente({
    super.key,
    required this.cuenta,
    required this.revision,
    required this.alActualizar,
  });

  final String cuenta;
  final RevisionRepartidor revision;

  /// Vuelve a preguntar al servidor.
  final Future<void> Function() alActualizar;

  @override
  State<RevisionPendiente> createState() => _RevisionPendienteState();
}

class _RevisionPendienteState extends State<RevisionPendiente> {
  Uint8List? _fotoVehiculo;
  Uint8List? _fotoVehiculo2;
  Uint8List? _fotoLicencia;
  late final _placa = TextEditingController(
    text: AlmacenVehiculo.de(widget.cuenta).placa,
  );
  bool _enviando = false;

  bool get _conMotor => AlmacenVehiculo.de(widget.cuenta).placa.isNotEmpty;

  @override
  void dispose() {
    _placa.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final nube = Nube.instancia;
    if (_enviando || nube is! NubeConRevision) return;
    setState(() => _enviando = true);
    try {
      final actual = AlmacenVehiculo.de(widget.cuenta);
      final placa = _placa.text.trim().toUpperCase();
      if (_conMotor && placa.isNotEmpty && placa != actual.placa) {
        await guardarFicha(
          widget.cuenta,
          vehiculo: (
            tipo: actual.tipo,
            cilindraje: actual.cilindraje,
            placa: placa,
          ),
        );
      }
      if (_fotoVehiculo != null) {
        await nube.subirDocumento('vehiculo', _fotoVehiculo!);
      }
      if (_fotoLicencia != null) {
        await nube.subirDocumento('licencia', _fotoLicencia!);
      }
      if (_fotoVehiculo2 != null) {
        await nube.subirDocumento('vehiculo2', _fotoVehiculo2!);
      }
      _fotoVehiculo = _fotoVehiculo2 = _fotoLicencia = null;
      await widget.alActualizar();
      if (mounted) mostrarAvisoFlotante(context, 'Enviado a revisión'.tr);
    } on ApiException catch (e) {
      if (mounted) mostrarError(context, e.mensaje);
    }
    if (mounted) setState(() => _enviando = false);
  }

  @override
  Widget build(BuildContext context) {
    final rechazado = widget.revision.estado == 'rechazado';
    final enviadas = widget.revision.documentos;
    final falta =
        !enviadas.contains('vehiculo') ||
        !enviadas.contains('vehiculo2') ||
        (_conMotor && !enviadas.contains('licencia'));
    final estado = rechazado
        ? (Icons.error_outline_rounded, 'Rechazado'.tr)
        : falta
        ? (Icons.add_a_photo_outlined, 'Faltan fotos'.tr)
        : (Icons.hourglass_top_rounded, 'En revisión'.tr);
    return PantallaEspera(
      hijos: [
        const DibujoEspera.revision(),
        const SizedBox(height: 16),
        Text(
          rechazado
              ? 'No pudimos aprobar tu registro'.tr
              : 'Estamos revisando tus datos'.tr,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: ColoresRegistro.verde,
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: rechazado
                  ? const Color(0xFFFBE3E0)
                  : const Color(0xFFFCEFC4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(estado.$1, size: 15, color: ColoresRegistro.texto),
                const SizedBox(width: 5),
                Text(
                  estado.$2,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: ColoresRegistro.texto,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          rechazado
              ? 'Motivo: {0}'.trCon([widget.revision.motivo])
              : falta
              ? 'Sube tus fotos para que podamos revisarte.'.tr
              : 'Cuando el administrador te apruebe podrás tomar pedidos.'.tr,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14.5, color: ColoresRegistro.texto),
        ),
        if (!rechazado && !falta) ...[
          const SizedBox(height: 8),
          Text(
            'Estamos verificando la información de tu perfil. Toca el botón para saber si ya terminamos.'
                .tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: ColoresRegistro.suave,
            ),
          ),
        ],
        if (rechazado || falta) ...[
          const SizedBox(height: 20),
          if (_conMotor && rechazado) ...[
            TextField(
              key: const Key('revision_placa'),
              controller: _placa,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [LengthLimitingTextInputFormatter(8)],
              decoration: InputDecoration(
                labelText: 'Número de placa'.tr,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
          ],
          FotoDocumento(
            titulo: _conMotor
                ? 'Foto del vehículo (con la placa)'.tr
                : 'Bicicleta de frente'.tr,
            foto: _fotoVehiculo,
            yaEnviada: !rechazado && enviadas.contains('vehiculo'),
            alElegir: (f) => setState(() => _fotoVehiculo = f),
          ),
          const SizedBox(height: 12),
          FotoDocumento(
            titulo: _conMotor ? 'Vehículo de lado'.tr : 'Bicicleta de lado'.tr,
            foto: _fotoVehiculo2,
            yaEnviada: !rechazado && enviadas.contains('vehiculo2'),
            alElegir: (f) => setState(() => _fotoVehiculo2 = f),
          ),
          if (_conMotor) ...[
            const SizedBox(height: 12),
            FotoDocumento(
              titulo: 'Foto de tu licencia'.tr,
              foto: _fotoLicencia,
              yaEnviada: !rechazado && enviadas.contains('licencia'),
              alElegir: (f) => setState(() => _fotoLicencia = f),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('revision_enviar'),
            onPressed:
                _enviando ||
                    (_fotoVehiculo == null &&
                        _fotoVehiculo2 == null &&
                        _fotoLicencia == null)
                ? null
                : _enviar,
            child: Text('Enviar a revisión'.tr),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton.icon(
          key: const Key('revision_actualizar'),
          onPressed: _enviando ? null : widget.alActualizar,
          style: FilledButton.styleFrom(
            backgroundColor: ColoresRegistro.verde,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(44),
          ),
          icon: const Icon(Icons.sync_rounded, size: 20),
          label: Text('Ver si ya me aprobaron'.tr),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => salirDeLaCuenta(context),
          style: TextButton.styleFrom(foregroundColor: ColoresRegistro.verde),
          child: Text('Cerrar sesión'.tr),
        ),
      ],
    );
  }
}
