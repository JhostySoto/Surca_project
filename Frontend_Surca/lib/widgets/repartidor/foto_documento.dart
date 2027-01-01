import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/fotos.dart';
import '../../l10n/traductor.dart';
import '../formulario_cuenta.dart';
import 'colores_registro.dart';

/// Abre la foto grande para revisarla; se puede acercar.
Future<void> verFoto(BuildContext context, Uint8List foto, String titulo) =>
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      titulo,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    key: const Key('cerrar_foto'),
                    tooltip: 'Cerrar'.tr,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: InteractiveViewer(
                maxScale: 5,
                child: Image.memory(foto, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );

/// Una foto de evidencia. Sin foto, se toca para elegirla; ya elegida, tocarla
/// la amplía y hay un botón aparte para cambiarla.
class FotoDocumento extends StatelessWidget {
  const FotoDocumento({
    super.key,
    required this.titulo,
    required this.foto,
    required this.alElegir,
    this.falta = false,
    this.yaEnviada = false,
  });

  /// Se puede cambiar en las pruebas.
  static ElegirFoto elegirFoto = elegirFotoDelTelefono;

  final String titulo;
  final Uint8List? foto;
  final ValueChanged<Uint8List> alElegir;

  /// Se intentó seguir sin ella.
  final bool falta;

  /// El servidor ya tiene una.
  final bool yaEnviada;

  Future<void> _elegir(BuildContext context) async {
    try {
      final elegida = await elegirFoto(ImageSource.gallery);
      if (elegida != null) alElegir(elegida);
    } on FotoNoAdmitida catch (e) {
      if (context.mounted) mostrarError(context, e.mensaje);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rojo = Theme.of(context).colorScheme.error;
    final lista = foto != null || yaEnviada;
    const letraTitulo = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: ColoresRegistro.texto,
    );
    final borde = BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: falta && !lista
            ? rojo
            : lista
            ? ColoresRegistro.verde
            : ColoresRegistro.borde,
        width: 1.4,
      ),
    );
    return Material(
      color: ColoresRegistro.campo,
      borderRadius: BorderRadius.circular(12),
      child: lista
          ? Container(
              padding: const EdgeInsets.all(10),
              decoration: borde,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(titulo, style: letraTitulo),
                  const SizedBox(height: 8),
                  if (foto != null)
                    Tooltip(
                      message: 'Toca para ampliar'.tr,
                      child: InkWell(
                        key: const Key('ampliar_foto'),
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => verFoto(context, foto!, titulo),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              ColoredBox(
                                color: Colors.white,
                                child: Image.memory(
                                  foto!,
                                  height: 120,
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.all(6),
                                child: CircleAvatar(
                                  radius: 14,
                                  backgroundColor: Colors.black54,
                                  child: Icon(
                                    Icons.zoom_in_rounded,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    Text(
                      'Ya enviada'.tr,
                      style: const TextStyle(
                        fontSize: 12,
                        color: ColoresRegistro.suave,
                      ),
                    ),
                  const SizedBox(height: 6),
                  // Discreto y aparte de la foto, para no competir con ella.
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _elegir(context),
                      style: TextButton.styleFrom(
                        foregroundColor: ColoresRegistro.verde,
                        backgroundColor: ColoresRegistro.verde.withValues(
                          alpha: 0.08,
                        ),
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        visualDensity: VisualDensity.compact,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: Theme.of(context).textTheme.labelLarge!
                            .copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      icon: const Icon(Icons.sync_rounded, size: 16),
                      label: Text('Cambiar'.tr),
                    ),
                  ),
                ],
              ),
            )
          : InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _elegir(context),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: borde,
                child: Row(
                  children: [
                    const SizedBox.square(
                      dimension: 46,
                      child: Icon(
                        Icons.add_a_photo_outlined,
                        color: ColoresRegistro.verde,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(titulo, style: letraTitulo),
                          Text(
                            falta
                                ? 'Falta esta foto'.tr
                                : 'Toca para elegirla'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              color: falta ? rojo : ColoresRegistro.suave,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
