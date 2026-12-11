import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../l10n/traductor.dart';

/// Silueta de una cesta, de un solo color.
class SiluetaCesta extends StatelessWidget {
  const SiluetaCesta({
    super.key,
    this.ancho = 160,
    this.color = SurcaFijos.verdeSuave,
  });

  final double ancho;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Cesta vacía'.tr,
      image: true,
      child: CustomPaint(
        size: Size(ancho, ancho * 0.82),
        painter: _PintorSilueta(color),
      ),
    );
  }
}

class _PintorSilueta extends CustomPainter {
  const _PintorSilueta(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // El dibujo se hace sobre 200 x 164.
    canvas.scale(size.width / 200);
    final relleno = Paint()..color = color;

    // Asa.
    canvas.drawPath(
      Path()
        ..moveTo(48, 70)
        ..cubicTo(56, -10, 144, -10, 152, 70),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 11,
    );
    // Borde de arriba.
    canvas.drawRRect(
      RRect.fromLTRBR(6, 62, 194, 84, const Radius.circular(11)),
      relleno,
    );
    // Cuerpo con las rendijas del tejido recortadas.
    var cuerpo = Path()
      ..moveTo(20, 90)
      ..lineTo(180, 90)
      ..lineTo(165, 148)
      ..quadraticBezierTo(161, 162, 146, 162)
      ..lineTo(54, 162)
      ..quadraticBezierTo(39, 162, 35, 148)
      ..close();
    for (final x in const [55.0, 85.0, 115.0, 145.0]) {
      cuerpo = Path.combine(
        PathOperation.difference,
        cuerpo,
        Path()..addRRect(
          RRect.fromLTRBR(x - 5, 102, x + 5, 148, const Radius.circular(5)),
        ),
      );
    }
    canvas.drawPath(cuerpo, relleno);
  }

  @override
  bool shouldRepaint(_PintorSilueta anterior) => anterior.color != color;
}
