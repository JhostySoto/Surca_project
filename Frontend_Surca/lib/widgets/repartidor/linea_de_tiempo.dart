import 'package:flutter/material.dart';

import '../../l10n/traductor.dart';
import '../../theme/app_theme.dart';
import 'colores_registro.dart';

/// Los tres pasos, unidos por una vía gruesa que se va pintando al avanzar.
/// Los ya hechos se pueden tocar para volver a ellos.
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

  static const _cambio = Duration(milliseconds: 350);

  /// Lo que falta por recorrer: un gris que sí se distingue sobre el blanco.
  static const _viaPendiente = Color(0xFFD5D8C8);

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < pasos.length; i++) Expanded(child: _paso(i)),
    ],
  );

  /// Medio tramo de la vía, a un lado del círculo.
  Widget _tramo({required bool hay, required bool recorrido}) => Expanded(
    child: AnimatedContainer(
      duration: _cambio,
      height: 6,
      color: !hay
          ? Colors.transparent
          : recorrido
          ? ColoresRegistro.verde
          : _viaPendiente,
    ),
  );

  Widget _paso(int i) {
    final (nombre, icono) = pasos[i];
    final hecho = i < actual;
    final aqui = i == actual;
    final circulo = AnimatedContainer(
      duration: _cambio,
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: hecho
            ? ColoresRegistro.verde
            : aqui
            ? ColoresRegistro.amarillo
            : Colors.white,
        border: Border.all(
          width: 3,
          color: hecho || aqui ? ColoresRegistro.verde : _viaPendiente,
        ),
        // El paso actual lleva un halo para que salte a la vista.
        boxShadow: [
          BoxShadow(
            color: ColoresRegistro.amarillo.withValues(alpha: aqui ? .35 : 0),
            spreadRadius: aqui ? 6 : 0,
          ),
        ],
      ),
      child: Icon(
        hecho ? Icons.check_rounded : icono,
        size: 21,
        color: hecho
            ? SurcaFijos.crema
            : aqui
            ? ColoresRegistro.verde
            : ColoresRegistro.suave,
      ),
    );
    final estado = Text(
      hecho
          ? 'Completado'.tr
          : aqui
          ? 'En curso'.tr
          : 'Pendiente'.tr,
      style: TextStyle(
        fontSize: 11,
        fontWeight: aqui ? FontWeight.w700 : FontWeight.w500,
        color: aqui
            ? ColoresRegistro.texto
            : hecho
            ? ColoresRegistro.verde
            : ColoresRegistro.suave,
      ),
    );
    return Semantics(
      button: hecho,
      selected: aqui,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: hecho ? () => alVolver(i) : null,
        child: Column(
          children: [
            const SizedBox(height: 5),
            Row(
              children: [
                _tramo(hay: i > 0, recorrido: i <= actual),
                circulo,
                _tramo(hay: i < pasos.length - 1, recorrido: hecho),
              ],
            ),
            const SizedBox(height: 7),
            // Si la letra es grande, el nombre se recorta en vez de salirse.
            Text(
              '${i + 1}. $nombre',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: aqui ? FontWeight.w800 : FontWeight.w600,
                color: hecho || aqui
                    ? ColoresRegistro.texto
                    : ColoresRegistro.suave,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: _cambio,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: ColoresRegistro.amarillo.withValues(alpha: aqui ? 1 : 0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: estado,
            ),
          ],
        ),
      ),
    );
  }
}
