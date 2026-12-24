import 'package:flutter/material.dart';

import '../../l10n/traductor.dart';

/// Formas de pago que se muestran. Ninguna mueve dinero real: solo queda
/// anotado cómo se va a pagar al recibir.
enum MetodoPago {
  efectivo('Efectivo', Icons.payments_outlined),
  transferencia('Transferencia bancaria', Icons.swap_horiz_rounded),
  qr('Pago con QR Surca', Icons.qr_code_2_rounded);

  const MetodoPago(this._etiqueta, this.icono);

  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
  final IconData icono;
}
