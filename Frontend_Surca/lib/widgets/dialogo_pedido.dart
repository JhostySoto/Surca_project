import 'package:flutter/material.dart';

import '../data/almacen_pagos.dart';
import '../screens/resumen_compra_screen.dart';

/// Muestra el resumen de cobro antes de enviar un pedido. Devuelve cómo va a
/// pagar la persona, o null si no confirma la compra.
Future<PagoElegido?> confirmarPedido(
  BuildContext context, {
  required List<ArticuloCompra> articulos,
  required int totalCentavos,
  List<String> avisos = const [],
  List<ParteProductor> partes = const [],
}) => Navigator.of(context).push<PagoElegido>(
  MaterialPageRoute(
    builder: (_) => ResumenCompraScreen(
      articulos: articulos,
      subtotalCentavos: totalCentavos,
      avisos: avisos,
      partes: partes,
    ),
  ),
);
