import 'package:flutter/material.dart';

import '../screens/resumen_compra_screen.dart';
import 'cobro/resumen_cobro.dart';

/// Muestra el resumen de cobro antes de enviar un pedido. Devuelve true si la
/// persona confirma la compra.
Future<bool> confirmarPedido(
  BuildContext context, {
  required List<FilaCobro> filas,
  required int totalCentavos,
  List<String> avisos = const [],
}) async {
  final respuesta = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => ResumenCompraScreen(
        filas: filas,
        subtotalCentavos: totalCentavos,
        avisos: avisos,
      ),
    ),
  );
  return respuesta ?? false;
}
