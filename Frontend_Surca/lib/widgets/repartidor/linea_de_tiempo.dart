import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../l10n/traductor.dart';

/// Pasos unidos por una línea. Los ya hechos quedan marcados y se pueden tocar
/// para volver a ellos.
class LineaDeTiempo extends StatelessWidget {
  const LineaDeTiempo({
    super.key,
    required this.pasos,
    required this.actual,
    required this.alVolver,
  });

  final List<(String, IconData)> pasos;
  final int actual;
  final ValueChanged<int> alVolver;

  static const _apagado = Color(0xFFD5DDCF);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < pasos.length; i++) Expanded(child: _paso(i)),
      ],
    );
  }

  Widget _tramo(bool visible, bool hecho) => Expanded(
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: 4,
      color: !visible
          ? Colors.transparent
          : hecho
          ? SurcaFijos.verdeOscuro
          : _apagado,
    ),
  );

  Widget _paso(int i) {
    final (nombre, icono) = pasos[i];
    final hecho = i < actual;
    final aqui = i == actual;
    return Semantics(
      button: hecho,
      selected: aqui,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: hecho ? () => alVolver(i) : null,
        child: Column(
          children: [
            Row(
              children: [
                _tramo(i > 0, i <= actual),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hecho || aqui
                        ? SurcaFijos.verdeOscuro
                        : SurcaFijos.crema,
                    border: Border.all(
                      color: hecho || aqui ? SurcaFijos.verdeOscuro : _apagado,
                      width: 3,
                    ),
                  ),
                  child: Icon(
                    hecho ? Icons.check_rounded : icono,
                    size: 20,
                    color: hecho || aqui ? SurcaFijos.crema : SurcaFijos.marron,
                  ),
                ),
                // Desde el paso actual sale medio tramo marcado.
                _tramo(i < pasos.length - 1, i <= actual),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${i + 1}. $nombre',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: aqui ? FontWeight.w800 : FontWeight.w600,
                color: aqui || hecho
                    ? SurcaFijos.verdeOscuro
                    : SurcaFijos.marron,
              ),
            ),
            Text(
              hecho
                  ? 'Completado'.tr
                  : aqui
                  ? 'En curso'.tr
                  : 'Pendiente'.tr,
              style: TextStyle(
                fontSize: 12,
                color: SurcaFijos.marron.withValues(alpha: .8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
