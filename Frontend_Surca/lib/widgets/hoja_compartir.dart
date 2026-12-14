import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/compartir/compartidor.dart';
import '../theme/app_theme.dart';
import '../l10n/traductor.dart';

/// Muestra desde abajo las formas de compartir [texto].
Future<void> mostrarHojaCompartir(BuildContext context, String texto) {
  final compartidor = Compartidor.instancia;
  // El aviso se muestra en la pantalla de atrás, que sigue viva.
  final avisos = ScaffoldMessenger.of(context);

  Future<void> copiar() async {
    await Clipboard.setData(ClipboardData(text: texto));
    avisos
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Texto copiado para compartir'.tr)),
      );
  }

  final codificado = Uri.encodeComponent(texto);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: SurcaColors.crema,
    showDragHandle: true,
    builder: (hoja) {
      void cerrar() => Navigator.of(hoja).pop();
      void abrir(String enlace) {
        compartidor.abrir(Uri.parse(enlace));
        cerrar();
      }

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            children: [
              Text(
                'Compartir producto'.tr,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: SurcaColors.verdeOscuro,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 12,
                children: [
                  if (compartidor.puedeAbrir) ...[
                    _Opcion(
                      icono: Icons.chat_rounded,
                      texto: 'WhatsApp',
                      alPulsar: () => abrir('https://wa.me/?text=$codificado'),
                    ),
                    _Opcion(
                      icono: Icons.mail_outline_rounded,
                      texto: 'Correo'.tr,
                      alPulsar: () => abrir(
                        'mailto:?subject=${Uri.encodeComponent('Surca')}'
                        '&body=$codificado',
                      ),
                    ),
                    _Opcion(
                      icono: Icons.tag_rounded,
                      texto: 'X',
                      alPulsar: () => abrir(
                        'https://twitter.com/intent/tweet?text=$codificado',
                      ),
                    ),
                  ],
                  if (compartidor.hayMenu)
                    _Opcion(
                      icono: Icons.apps_rounded,
                      texto: 'Más apps'.tr,
                      alPulsar: () async {
                        // Se llama antes de cerrar: el navegador exige que
                        // salga directamente del toque.
                        final abierto = compartidor.abrirMenu(texto);
                        cerrar();
                        if (!await abierto) await copiar();
                      },
                    ),
                  _Opcion(
                    icono: Icons.copy_rounded,
                    texto: 'Copiar texto'.tr,
                    alPulsar: () {
                      cerrar();
                      copiar();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Círculo con ícono y nombre.
class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.icono,
    required this.texto,
    required this.alPulsar,
  });

  final IconData icono;
  final String texto;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: alPulsar,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 96,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: SurcaColors.verdeOscuro,
                child: Icon(icono, size: 28, color: SurcaColors.crema),
              ),
              const SizedBox(height: 8),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
