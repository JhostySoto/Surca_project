import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../tema/tema_app.dart';

/// Lomas, surcos y matas de pasto detrás del saludo. Es solo un adorno: no
/// recibe toques y se dibuja una vez.
class FondoCatalogo extends StatelessWidget {
  const FondoCatalogo({super.key});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _PintorFondo(
            tierra: colores.secondary,
            campo: ColoresMarca.verdeSuave,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _PintorFondo extends CustomPainter {
  const _PintorFondo({required this.tierra, required this.campo});

  final Color tierra;
  final Color campo;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Paint relleno(Color color, double opacidad) =>
        Paint()..color = color.withValues(alpha: opacidad);
    Paint trazo(Color color, double opacidad, double grosor) => Paint()
      ..color = color.withValues(alpha: opacidad)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = grosor;

    // Loma verde del fondo, más alta a la derecha.
    final lejana = Path()
      ..moveTo(0, h * .66)
      ..cubicTo(w * .25, h * .52, w * .42, h * .74, w * .62, h * .56)
      ..cubicTo(w * .78, h * .42, w * .90, h * .50, w, h * .46)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(lejana, relleno(campo, .28));

    // Loma color tierra, delante y a la izquierda.
    final cercana = Path()
      ..moveTo(0, h * .58)
      ..cubicTo(w * .20, h * .48, w * .40, h * .62, w * .56, h * .74)
      ..cubicTo(w * .68, h * .83, w * .80, h * .86, w, h * .84)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(cercana, relleno(tierra, .14));

    // Campo verde al frente.
    final frente = Path()
      ..moveTo(0, h * .84)
      ..cubicTo(w * .30, h * .72, w * .55, h * .96, w, h * .66)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(frente, relleno(campo, .22));

    // Surcos que se abren desde un punto, solo dentro del campo de la derecha.
    canvas
      ..save()
      ..clipPath(frente);
    final origen = Offset(w * .60, h * .76);
    for (var i = 0; i < 9; i++) {
      final fin = Offset(w * 1.05, h * (.62 + i * .075));
      final surco = Path()
        ..moveTo(origen.dx, origen.dy)
        ..quadraticBezierTo(w * .80, h * (.68 + i * .035), fin.dx, fin.dy);
      canvas.drawPath(surco, trazo(tierra, .22, 1.4));
    }
    canvas.restore();

    // Matas de pasto en las orillas.
    void mata(Offset pie, double alto) {
      for (var i = -3; i <= 3; i++) {
        final largo = alto * (1 - i.abs() * .16);
        final angulo = i * .30;
        final punta = pie + Offset(math.sin(angulo), -math.cos(angulo)) * largo;
        final hoja = Path()
          ..moveTo(pie.dx + i * 1.5, pie.dy)
          ..quadraticBezierTo(
            pie.dx + i * 2.0,
            pie.dy - largo * .65,
            punta.dx,
            punta.dy,
          );
        canvas.drawPath(hoja, trazo(tierra, .30, 1.6));
      }
    }

    mata(Offset(10, h * .60), 20);
    mata(Offset(w - 26, h * .97), 30);
  }

  @override
  bool shouldRepaint(_PintorFondo anterior) =>
      anterior.tierra != tierra || anterior.campo != campo;
}
