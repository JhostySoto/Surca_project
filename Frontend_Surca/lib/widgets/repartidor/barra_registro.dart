import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../logo_en_circulo.dart';
import '../../l10n/traductor.dart';

/// Barra de arriba del registro de repartidor: volver, marca, ciudad y ayuda.
class BarraRegistro extends StatelessWidget {
  const BarraRegistro({
    super.key,
    required this.alVolver,
    required this.alAyuda,
  });

  final VoidCallback alVolver;
  final VoidCallback alAyuda;

  static const _linea = Color(0xFFE4DCC9);

  Widget _accion(
    bool conTexto,
    String texto,
    IconData icono,
    Color color,
    VoidCallback alPulsar,
  ) => conTexto
      ? TextButton.icon(
          onPressed: alPulsar,
          style: TextButton.styleFrom(foregroundColor: color),
          icon: Icon(icono, size: 20),
          label: Text(texto),
        )
      : IconButton(
          tooltip: texto,
          onPressed: alPulsar,
          icon: Icon(icono, size: 22, color: color),
        );

  @override
  Widget build(BuildContext context) {
    // En pantalla angosta quedan solo volver y la marca.
    final ancha = MediaQuery.sizeOf(context).width >= 700;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: SurcaFijos.crema,
        border: Border(bottom: BorderSide(color: _linea)),
      ),
      child: SizedBox(
        height: 56,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: ancha ? 24 : 8),
          child: Row(
            children: [
              _accion(
                ancha,
                'Volver'.tr,
                Icons.arrow_back_rounded,
                SurcaFijos.verdeOscuro,
                alVolver,
              ),
              const SizedBox(width: 12),
              const ExcludeSemantics(child: LogoEnCirculo(diametro: 36)),
              const SizedBox(width: 8),
              const Text(
                'Surca',
                style: TextStyle(
                  fontFamily: 'NotoSerif',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: SurcaFijos.verdeOscuro,
                ),
              ),
              if (ancha) ...[
                const SizedBox(width: 10),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: SurcaFijos.marron.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      'Repartidores'.tr,
                      style: const TextStyle(
                        fontSize: 12,
                        color: SurcaFijos.marron,
                      ),
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (ancha) ...[
                const Icon(
                  Icons.place_outlined,
                  size: 18,
                  color: SurcaFijos.marron,
                ),
                const SizedBox(width: 4),
                Text(
                  'Loja, Ecuador'.tr,
                  style: const TextStyle(color: SurcaFijos.marron),
                ),
                const SizedBox(width: 16),
              ],
              _accion(
                ancha,
                'Ayuda'.tr,
                Icons.help_outline_rounded,
                SurcaFijos.marron,
                alAyuda,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
