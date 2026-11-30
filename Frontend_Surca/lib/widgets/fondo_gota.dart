import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Un punto verde que cae al centro, rebota un poco y se expande hasta cubrir
/// toda la pantalla.
class FondoGota extends StatelessWidget {
  const FondoGota({
    super.key,
    required this.caida,
    required this.rebote,
    required this.expansion,
  });

  final Animation<double> caida;
  final Animation<double> rebote;
  final Animation<double> expansion;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _PintorGota(caida, rebote, expansion),
    ),
  );
}

class _PintorGota extends CustomPainter {
  _PintorGota(this.caida, this.rebote, this.expansion)
    : super(repaint: Listenable.merge([caida, rebote, expansion]));

  final Animation<double> caida;
  final Animation<double> rebote;
  final Animation<double> expansion;

  static const _radio = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()..color = SurcaColors.verdeOscuro;
    final centro = size.center(Offset.zero);

    if (expansion.value > 0) {
      // Hasta la esquina más lejana, para que no quede ningún borde crema.
      final total = centro.distance + 2;
      canvas.drawCircle(
        centro,
        _radio + (total - _radio) * expansion.value,
        pintura,
      );
      return;
    }

    const arriba = -_radio * 2;
    final y = arriba + (centro.dy - arriba) * caida.value;
    // Se estira mientras cae y se aplasta al llegar.
    final estira = math.sin(math.pi * caida.value) * 0.45;
    final aplasta = math.sin(math.pi * rebote.value) * 0.45;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centro.dx, y),
        width: _radio * 2 * (1 - estira * 0.4 + aplasta),
        height: _radio * 2 * (1 + estira - aplasta * 0.8),
      ),
      pintura,
    );
  }

  @override
  bool shouldRepaint(_PintorGota anterior) => false;
}
