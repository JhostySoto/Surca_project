import 'package:flutter/material.dart';

import '../../l10n/traductor.dart';

/// Cinco estrellas que se llenan según la calificación (de 0 a 5). Una
/// calificación como 4,9 deja la última llena en su mayor parte.
class EstrellasCalificacion extends StatelessWidget {
  const EstrellasCalificacion(this.valor, {super.key, this.tamano = 13});

  final double valor;
  final double tamano;

  static const _color = Color(0xFFD99A00);

  @override
  Widget build(BuildContext context) {
    final vacia = Icon(Icons.star_outline_rounded, size: tamano, color: _color);
    return Semantics(
      label: 'Calificación: {0} de 5'.trCon([
        valor.toStringAsFixed(1).replaceAll('.', ','),
      ]),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++)
            Stack(
              children: [
                vacia,
                // La parte llena de esta estrella: entera, a medias o nada.
                ClipRect(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: (valor - i).clamp(0.0, 1.0),
                    child: Icon(
                      Icons.star_rounded,
                      size: tamano,
                      color: _color,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
