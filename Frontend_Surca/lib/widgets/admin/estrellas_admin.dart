import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../l10n/traductor.dart';
import '../repartidor/estrellas.dart';
import 'piezas_admin.dart';

/// Texto corto de la calificación: "4,8 (12)".
String textoCalificacion(Fila u) {
  final valor = u['estrellas'] as num?;
  if (valor == null) return 'Sin calificaciones todavía'.tr;
  final texto = valor.toStringAsFixed(1).replaceAll('.', ',');
  return '$texto (${u['opiniones'] ?? 0})';
}

/// Las estrellas de un productor o de un repartidor.
class EstrellasAdmin extends StatelessWidget {
  const EstrellasAdmin(this.cuenta, {super.key, this.tamano = 16});

  final Fila cuenta;
  final double tamano;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      EstrellasCalificacion(
        (cuenta['estrellas'] as num?)?.toDouble() ?? 0,
        tamano: tamano,
      ),
      Text(textoCalificacion(cuenta), style: letraTenue(context, 12.5)),
    ],
  );
}
