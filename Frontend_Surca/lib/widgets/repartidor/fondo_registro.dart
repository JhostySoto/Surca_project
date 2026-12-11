import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../adornos_bienvenida.dart';

/// Cerros claros como de acuarela, sembríos y ramas en las esquinas, detrás
/// del registro de repartidor. Todo está dibujado aquí.
class FondoRegistro extends StatelessWidget {
  const FondoRegistro({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(size: Size.infinite, painter: _PintorRegistro()),
  );
}

class _PintorRegistro extends CustomPainter {
  const _PintorRegistro();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = SurcaFijos.crema);

    /// Una fila de cerros suaves que se desvanece hacia abajo.
    void cerros(double alto, List<double> cimas, Color color) {
      final camino = Path()..moveTo(0, h);
      final paso = w / (cimas.length - 1);
      camino.lineTo(0, h * (alto + cimas.first));
      for (var i = 1; i < cimas.length; i++) {
        camino.cubicTo(
          paso * (i - .5),
          h * (alto + cimas[i - 1]),
          paso * (i - .5),
          h * (alto + cimas[i]),
          paso * i,
          h * (alto + cimas[i]),
        );
      }
      camino
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(
        camino,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, color.withValues(alpha: .06)],
          ).createShader(Rect.fromLTRB(0, h * (alto - .08), w, h)),
      );
    }

    const verde = SurcaFijos.verdeSuave;
    cerros(.62, [
      .02,
      -.05,
      .04,
      -.02,
      .05,
      -.04,
      .01,
    ], verde.withValues(alpha: .28));
    cerros(.72, [
      -.01,
      .04,
      -.03,
      .05,
      -.02,
      .02,
    ], verde.withValues(alpha: .32));
    cerros(.83, [.03, -.02, .02, -.03, .01], verde.withValues(alpha: .38));

    // Surcos que bajan desde el horizonte.
    final surco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = SurcaFijos.marron.withValues(alpha: .10);
    for (var i = -6; i <= 6; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(w * (.5 + i * .025), h * .86)
          ..quadraticBezierTo(
            w * (.5 + i * .07),
            h * .93,
            w * (.5 + i * .13),
            h,
          ),
        surco,
      );
    }

    // Ramas en las dos esquinas de abajo.
    final alto = (h * .34).clamp(120.0, 260.0);
    for (final lado in const [1.0, -1.0]) {
      Offset p(double dentro, double arriba) =>
          Offset(lado > 0 ? dentro : w - dentro, h - arriba);
      dibujarRama(
        canvas,
        desde: p(-10, 0),
        control: p(10, alto * .6),
        hasta: p(36, alto),
        hoja: 34,
        hojas: 9,
        color: verde.withValues(alpha: .75),
      );
      dibujarRama(
        canvas,
        desde: p(0, -10),
        control: p(60, alto * .35),
        hasta: p(150, alto * .48),
        hoja: 28,
        hojas: 8,
        color: SurcaFijos.verdeOscuro.withValues(alpha: .38),
      );
      dibujarRama(
        canvas,
        desde: p(20, -10),
        control: p(80, alto * .15),
        hasta: p(190, alto * .16),
        hoja: 18,
        hojas: 7,
        color: SurcaFijos.marron.withValues(alpha: .35),
      );
    }
  }

  @override
  bool shouldRepaint(_PintorRegistro anterior) => false;
}
