import 'package:flutter/material.dart';

/// Fondo del registro de repartidor en pantalla ancha: crema con círculos
/// suaves, detrás de la tarjeta.
class FondoRegistro extends StatelessWidget {
  const FondoRegistro({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(size: Size.infinite, painter: _PintorFondo()),
  );
}

class _PintorFondo extends CustomPainter {
  const _PintorFondo();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFAF6EC),
    );
    final circulo = Paint()..color = const Color(0x141B3F26);
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(Offset(w * .05, h * .06), h * .26, circulo);
    canvas.drawCircle(Offset(w * .96, h * .04), h * .22, circulo);
    canvas.drawCircle(Offset(w * .03, h * .96), h * .24, circulo);
    canvas.drawCircle(Offset(w * .93, h * .9), h * .2, circulo);
  }

  @override
  bool shouldRepaint(_PintorFondo anterior) => false;
}
