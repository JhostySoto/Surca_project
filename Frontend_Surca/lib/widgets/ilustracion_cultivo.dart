import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

/// Carretilla junto a un surco con brotes, dibujada para Surca.
class IlustracionCultivo extends StatelessWidget {
  const IlustracionCultivo({super.key, this.ancho = 220});

  final double ancho;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(ancho, ancho * 170 / 240),
      painter: const _PintorCultivo(),
    ),
  );
}

/// Hoja con forma de gota entre su base y su punta.
void _hoja(
  Canvas canvas,
  Offset base,
  Offset punta,
  double grosor,
  Color color,
) {
  final medio = Offset.lerp(base, punta, 0.5)!;
  final eje = punta - base;
  final lado = Offset(-eje.dy, eje.dx) / eje.distance * grosor;
  canvas.drawPath(
    Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        medio.dx + lado.dx,
        medio.dy + lado.dy,
        punta.dx,
        punta.dy,
      )
      ..quadraticBezierTo(
        medio.dx - lado.dx,
        medio.dy - lado.dy,
        base.dx,
        base.dy,
      )
      ..close(),
    Paint()..color = color,
  );
}

Paint _linea(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class _PintorCultivo extends CustomPainter {
  const _PintorCultivo();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 240);
    const claro = ColoresMarca.cultivoClaro;
    const suave = ColoresMarca.verdeSuave;
    const medio = ColoresMarca.cultivoMedio;
    const tierra = ColoresMarca.marron;
    const oscura = ColoresMarca.tierraOscura;

    // Fondo suave.
    canvas.drawOval(
      const Rect.fromLTWH(34, 30, 172, 122),
      Paint()..color = claro.withValues(alpha: 0.55),
    );

    // Planta alta.
    canvas.drawLine(
      const Offset(92, 124),
      const Offset(92, 30),
      _linea(medio, 4),
    );
    _hoja(canvas, const Offset(92, 34), const Offset(92, 4), 15, suave);
    _hoja(canvas, const Offset(92, 62), const Offset(58, 38), 16, suave);
    _hoja(canvas, const Offset(92, 56), const Offset(124, 34), 15, medio);
    _hoja(canvas, const Offset(92, 90), const Offset(64, 72), 13, medio);
    _hoja(canvas, const Offset(92, 86), const Offset(118, 68), 13, suave);

    // Surcos de tierra.
    for (final (rect, color) in const [
      (Rect.fromLTRB(16, 108, 118, 134), tierra),
      (Rect.fromLTRB(10, 130, 150, 156), oscura),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(13)),
        Paint()..color = color,
      );
    }
    // Brotes.
    for (final p in const [
      Offset(36, 110),
      Offset(62, 111),
      Offset(34, 134),
      Offset(72, 134),
      Offset(110, 134),
    ]) {
      _hoja(canvas, p, p + const Offset(-12, -14), 6, suave);
      _hoja(canvas, p, p + const Offset(12, -15), 6, medio);
      _hoja(canvas, p, p + const Offset(0, -20), 6, suave);
    }

    // Carretilla.
    canvas.drawPath(
      Path()
        ..moveTo(146, 122)
        ..lineTo(210, 100)
        ..quadraticBezierTo(222, 82, 232, 80),
      _linea(tierra, 5),
    );
    canvas.drawLine(
      const Offset(184, 112),
      const Offset(198, 150),
      _linea(tierra, 5),
    );
    final cuba = Path()
      ..moveTo(126, 94)
      ..lineTo(214, 86)
      ..lineTo(190, 124)
      ..lineTo(148, 126)
      ..close();
    canvas.drawPath(cuba, Paint()..color = suave);
    canvas.drawPath(cuba, _linea(medio, 4));
    canvas.drawLine(
      const Offset(122, 93),
      const Offset(218, 84),
      _linea(medio, 7),
    );
    canvas.drawCircle(const Offset(150, 140), 17, Paint()..color = oscura);
    canvas.drawCircle(const Offset(150, 140), 6, Paint()..color = claro);

    // Piso.
    canvas.drawLine(
      const Offset(8, 160),
      const Offset(226, 160),
      _linea(tierra.withValues(alpha: 0.35), 4),
    );
  }

  @override
  bool shouldRepaint(_PintorCultivo anterior) => false;
}
