import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Indicador de carga de Surca: un brote que crece de la tierra, abre sus hojas
/// y vuelve a empezar. Reemplaza al círculo de siempre.
class BroteCargando extends StatefulWidget {
  const BroteCargando({super.key, this.tamano = 110});

  final double tamano;

  @override
  State<BroteCargando> createState() => _BroteCargandoState();
}

class _BroteCargandoState extends State<BroteCargando>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reloj = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _reloj,
          builder: (context, _) => CustomPaint(
            size: Size(widget.tamano, widget.tamano),
            painter: _PintorBrote(
              avance: _reloj.value,
              tallo: colores.primary,
              hoja: colores.primary.withValues(alpha: 0.55),
              tierra: colores.secondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _PintorBrote extends CustomPainter {
  const _PintorBrote({
    required this.avance,
    required this.tallo,
    required this.hoja,
    required this.tierra,
  });

  /// De 0 a 1 en cada vuelta: crece hasta el 70 %, se queda y se desvanece.
  final double avance;
  final Color tallo;
  final Color hoja;
  final Color tierra;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 110;
    canvas.scale(u);
    final crece = Curves.easeOutCubic.transform((avance / 0.7).clamp(0.0, 1.0));
    final sale = ((avance - 0.85) / 0.15).clamp(0.0, 1.0);
    final opacidad = 1 - sale;

    // Tierra: un montoncito que siempre está.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(55, 98), width: 62, height: 12),
      Paint()..color = tierra.withValues(alpha: 0.35),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(55, 96), width: 40, height: 9),
      Paint()..color = tierra.withValues(alpha: 0.55),
    );

    if (opacidad <= 0 || crece <= 0) return;
    canvas.saveLayer(
      const Rect.fromLTWH(0, 0, 110, 110),
      Paint()..color = Colors.white.withValues(alpha: opacidad),
    );

    // Tallo con una curvita suave.
    const base = Offset(55, 95);
    final altura = 62 * crece;
    final punta = Offset(55 + 3 * crece, base.dy - altura);
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(
          55 - 6 * crece,
          base.dy - altura * .5,
          punta.dx,
          punta.dy,
        ),
      Paint()
        ..color = tallo
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3.4,
    );

    // Hojas: cada una se abre cuando el tallo llega a su altura.
    double abre(double desde) =>
        Curves.easeOutBack.transform(((crece - desde) / .3).clamp(0.0, 1.0));
    void hojaEn(double altoRel, double lado, double desde, double largo) {
      final k = abre(desde);
      if (k <= 0) return;
      final pie = Offset(55 + 3 * crece * altoRel, base.dy - altura * altoRel);
      canvas
        ..save()
        ..translate(pie.dx, pie.dy)
        ..rotate(lado * (math.pi / 2.7) * (0.6 + 0.4 * k))
        ..scale(k);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(largo * .35, -largo * .55, 0, -largo)
          ..quadraticBezierTo(-largo * .35, -largo * .55, 0, 0),
        Paint()..color = hoja,
      );
      canvas.restore();
    }

    hojaEn(.38, -1, .30, 24);
    hojaEn(.38, 1, .36, 24);
    hojaEn(.68, -1, .55, 20);
    hojaEn(.68, 1, .62, 20);
    // Hojita de la punta.
    final k = abre(.8);
    if (k > 0) {
      canvas
        ..save()
        ..translate(punta.dx, punta.dy)
        ..scale(k);
      canvas.drawPath(
        Path()
          ..moveTo(0, 2)
          ..quadraticBezierTo(8, -8, 0, -18)
          ..quadraticBezierTo(-8, -8, 0, 2),
        Paint()..color = tallo,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorBrote anterior) =>
      anterior.avance != avance ||
      anterior.tallo != tallo ||
      anterior.hoja != hoja ||
      anterior.tierra != tierra;
}
