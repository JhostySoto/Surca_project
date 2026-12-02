import 'package:flutter/material.dart';

/// Montañas, sembríos y hojas muy suaves detrás de la cabecera. Es solo un
/// adorno: no recibe toques y se dibuja una vez.
class FondoCatalogo extends StatelessWidget {
  const FondoCatalogo({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(painter: _PintorFondo(color), size: Size.infinite),
      ),
    );
  }
}

class _PintorFondo extends CustomPainter {
  const _PintorFondo(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    Paint suave(double opacidad) =>
        Paint()..color = color.withValues(alpha: opacidad);

    // Cerros al fondo, a la derecha de la cabecera.
    final cerros = Path()
      ..moveTo(w * 0.38, 190)
      ..lineTo(w * 0.55, 108)
      ..lineTo(w * 0.66, 148)
      ..lineTo(w * 0.8, 92)
      ..lineTo(w, 176)
      ..lineTo(w, 220)
      ..lineTo(w * 0.38, 220)
      ..close();
    canvas.drawPath(cerros, suave(0.07));

    // Sembríos en franjas curvas.
    for (var i = 0; i < 3; i++) {
      final y = 200.0 + i * 26;
      final franja = Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(w * 0.35, y - 26, w * 0.7, y + 4)
        ..quadraticBezierTo(w * 0.9, y + 18, w, y - 6)
        ..lineTo(w, y + 22)
        ..quadraticBezierTo(w * 0.9, y + 40, w * 0.7, y + 26)
        ..quadraticBezierTo(w * 0.35, y, 0, y + 22)
        ..close();
      canvas.drawPath(franja, suave(0.05));
    }

    // Dos hojas.
    void hoja(double x, double y, double giro, double largo) {
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(giro)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: largo * 0.55,
            height: largo,
          ),
          suave(0.09),
        )
        ..restore();
    }

    hoja(w * 0.68, 70, -0.5, 74);
    hoja(w * 0.9, 96, 0.6, 62);
  }

  @override
  bool shouldRepaint(_PintorFondo anterior) => anterior.color != color;
}
