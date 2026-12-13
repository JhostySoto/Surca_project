import 'dart:math' as math;

import 'package:flutter/material.dart';

/// La «G» de cuatro colores que Google pide en su botón de ingreso.
class LogoGoogle extends StatelessWidget {
  const LogoGoogle({super.key, this.lado = 19});

  final double lado;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(lado), painter: const _PintorG()),
  );
}

class _PintorG extends CustomPainter {
  const _PintorG();

  static const _azul = Color(0xFF4285F4);
  static const _verde = Color(0xFF34A853);
  static const _amarillo = Color(0xFFFBBC05);
  static const _rojo = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final grosor = size.width * .2;
    final aro = Offset.zero & size;
    final centro = aro.center;
    final zona = aro.deflate(grosor / 2);
    // Los tramos, en grados desde las 3 y en el sentido del reloj.
    for (final (desde, abarca, color) in const [
      (0.0, 45.0, _azul),
      (45.0, 110.0, _verde),
      (155.0, 50.0, _amarillo),
      (205.0, 110.0, _rojo),
    ]) {
      canvas.drawArc(
        zona,
        desde * math.pi / 180,
        abarca * math.pi / 180,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor
          ..color = color,
      );
    }
    // La barra del medio.
    canvas.drawRect(
      Rect.fromLTRB(
        centro.dx,
        centro.dy - grosor / 2,
        size.width,
        centro.dy + grosor / 2,
      ),
      Paint()..color = _azul,
    );
  }

  @override
  bool shouldRepaint(_PintorG anterior) => false;
}
