import 'dart:math' as math;

import 'package:flutter/material.dart';

/// El logo de WhatsApp dibujado en la app: globo con punta y, dentro, el
/// auricular. Marca el botón que abre WhatsApp.
class LogoWhatsApp extends StatelessWidget {
  const LogoWhatsApp({super.key, this.tamano = 24});

  final double tamano;

  static const verde = Color(0xFF36BE68);

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tamano,
    child: const CustomPaint(painter: _Logo()),
  );
}

class _Logo extends CustomPainter {
  const _Logo();

  /// El dibujo está medido sobre un cuadro de 345 que empieza en (198, 169).
  static const _lado = 345.0;
  static const _centro = Offset(371, 340);

  /// Un anillo del globo: el arco va de [desde] a [hasta] (en grados) y se
  /// cierra por la [punta].
  static Path _globo(double radio, double desde, double hasta, Offset punta) {
    final caja = Rect.fromCircle(center: _centro, radius: radio);
    return Path()
      ..arcTo(
        caja,
        desde * math.pi / 180,
        (360 - desde + hasta) * math.pi / 180,
        true,
      )
      ..lineTo(punta.dx, punta.dy)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / _lado)
      ..translate(-198, -169);

    final fuera = _globo(171, 150.9, 118.4, const Offset(198, 514));
    final dentro = _globo(140, 146, 124, const Offset(243, 469));
    // Por capas: restar un camino del otro salía relleno en el navegador.
    canvas
      ..drawPath(fuera, Paint()..color = LogoWhatsApp.verde)
      ..drawPath(dentro, Paint()..color = Colors.white);

    final auricular = Path()
      ..moveTo(318, 263)
      ..cubicTo(327, 262, 332, 268, 336, 278)
      ..cubicTo(345, 300, 346, 303, 340, 311)
      ..cubicTo(330, 324, 328, 325, 333, 333)
      ..cubicTo(347, 355, 364, 369, 388, 378)
      ..cubicTo(396, 381, 397, 376, 405, 366)
      ..cubicTo(412, 356, 417, 355, 427, 359)
      ..cubicTo(452, 371, 456, 373, 455, 383)
      ..cubicTo(453, 404, 431, 416, 412, 415)
      ..cubicTo(382, 413, 350, 394, 326, 367)
      ..cubicTo(304, 342, 288, 316, 289, 294)
      ..cubicTo(290, 276, 304, 264, 318, 263)
      ..close();
    canvas.drawPath(auricular, Paint()..color = LogoWhatsApp.verde);
  }

  @override
  bool shouldRepaint(_Logo oldDelegate) => false;
}
