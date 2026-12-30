import 'dart:math' as math;

import 'package:flutter/material.dart';

/// El fondo de la puerta del ingreso en computadora: un cuadro verde, curvo por
/// el lado del formulario, con productos y surcos dibujados en líneas claras.
/// Al ingresar salen maíz, trigo y plátanos; al crear la cuenta, zanahorias,
/// tomates, aguacate, naranjas y cebolla.
class PaisajeAcceso extends StatelessWidget {
  const PaisajeAcceso({
    super.key,
    this.avance = const AlwaysStoppedAnimation(0),
  });

  /// Dónde está la puerta: 0 a la derecha (ingreso, curva a la izquierda) y 1 a
  /// la izquierda (registro, curva a la derecha).
  final Animation<double> avance;

  /// Las enredaderas del fondo miran esto. Las pruebas las dejan quietas: un
  /// movimiento sin fin no dejaría terminar a `pumpAndSettle`.
  static bool animar = true;

  static const verde = Color(0xFF1B3B22);

  /// Los dibujos de un lado se desvanecen mientras aparecen los del otro.
  Widget _dibujos(Animation<double> opacidad, {required bool registro}) =>
      FadeTransition(
        opacity: opacidad,
        child: RepaintBoundary(
          child: CustomPaint(painter: _Campo(registro: registro)),
        ),
      );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      clipper: _Curva(avance),
      child: ColoredBox(
        color: verde,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _dibujos(ReverseAnimation(avance), registro: false),
            _dibujos(avance, registro: true),
          ],
        ),
      ),
    ),
  );
}

/// Las dos esquinas grandes del lado que mira al formulario. Al correr la
/// puerta la curva pasa de un lado al otro.
class _Curva extends CustomClipper<RRect> {
  _Curva(this.avance) : super(reclip: avance);

  final Animation<double> avance;

  @override
  RRect getClip(Size size) {
    final arriba = Radius.elliptical(
      math.min(size.width * .36, 210),
      math.min(size.height * .30, 220),
    );
    final abajo = Radius.elliptical(
      math.min(size.width * .25, 140),
      math.min(size.height * .24, 160),
    );
    final t = avance.value.clamp(0.0, 1.0);
    return RRect.fromRectAndCorners(
      Offset.zero & size,
      topLeft: arriba * (1 - t),
      bottomLeft: abajo * (1 - t),
      topRight: arriba * t,
      bottomRight: abajo * t,
    );
  }

  @override
  bool shouldReclip(_Curva anterior) => anterior.avance != avance;
}

/// Los dibujos. Cada grupo se pega a su esquina, así no se descuadra con el
/// tamaño de la ventana. Las medidas son para un cuadro de 540 de ancho.
class _Campo extends CustomPainter {
  const _Campo({required this.registro});

  final bool registro;

  static const _linea = Color(0x85E4EFDA);
  static const _tierra = Color(0xFFD9A877);
  static const _brotes = Color(0xFFA9CF8E);

  Paint get _trazo => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = _linea;

  @override
  void paint(Canvas canvas, Size size) {
    final s = (size.width / 540).clamp(.6, 1.15);
    final ancho = size.width / s;
    final alto = size.height / s;
    canvas
      ..save()
      ..scale(s);
    registro ? _huerta(canvas, ancho, alto) : _cosecha(canvas, ancho, alto);
    canvas.restore();
  }

  /// Los productos del ingreso.
  void _cosecha(Canvas canvas, double ancho, double alto) {
    _surcos(canvas, ancho, alto);
    // La mazorca va un poco adentro para que la curva no la corte.
    canvas
      ..save()
      ..translate(34, 30);
    _maiz(canvas);
    canvas.restore();
    _hilos(canvas, ancho, alto);
    // Del trigo a los plátanos.
    canvas.drawPath(
      Path()
        ..moveTo(ancho - 6, 226)
        ..cubicTo(
          ancho - 46,
          262,
          ancho - 44,
          300,
          ancho - 40,
          alto * .52 - 14,
        ),
      _trazo,
    );
    _espiga(canvas, Offset(ancho - 4, 196), Offset(ancho - 122, 76));
    _espiga(canvas, Offset(ancho + 8, 226), Offset(ancho - 124, 142));
    _espiga(canvas, Offset(72, alto - 100), Offset(46, alto - 300));
    _platanos(canvas, Offset(ancho - 42, alto * .52));
    _brote(canvas, Offset(ancho * .75, alto - 82));
  }

  /// Los productos de crear cuenta. Aquí la curva queda a la derecha, así que
  /// los surcos y los hilos se miran en espejo y los dibujos de ese lado van
  /// más adentro.
  void _huerta(Canvas canvas, double ancho, double alto) {
    canvas
      ..save()
      ..translate(ancho, 0)
      ..scale(-1, 1);
    _surcos(canvas, ancho, alto);
    _hilos(canvas, ancho, alto);
    canvas.restore();
    _zanahoria(canvas, const Offset(92, 92), .55, 1);
    _zanahoria(canvas, const Offset(142, 112), .85, .82);
    _tomates(canvas, Offset(ancho - 150, 66));
    _aguacate(canvas, Offset(72, alto - 205));
    _naranja(canvas, Offset(ancho - 62, alto * .55));
    _cebolla(canvas, Offset(ancho * .70, alto - 74));
  }

  /// Una zanahoria inclinada, con sus hojas. [cuello] es donde nacen.
  void _zanahoria(Canvas canvas, Offset cuello, double giro, double tamano) {
    canvas
      ..save()
      ..translate(cuello.dx, cuello.dy)
      ..rotate(giro)
      ..scale(tamano)
      ..drawPath(
        Path()
          ..moveTo(-24, 6)
          ..cubicTo(-22, -10, 22, -10, 24, 6)
          ..cubicTo(20, 46, 8, 92, 0, 124)
          ..cubicTo(-8, 92, -20, 46, -24, 6)
          ..close()
          // Las marcas de la piel.
          ..moveTo(-20, 26)
          ..quadraticBezierTo(-10, 30, -2, 26)
          ..moveTo(18, 48)
          ..quadraticBezierTo(8, 52, 2, 48)
          ..moveTo(-12, 70)
          ..quadraticBezierTo(-6, 74, 0, 70),
        _trazo..color = _tierra,
      )
      ..drawPath(
        Path()
          ..moveTo(0, -6)
          ..quadraticBezierTo(-4, -34, -30, -56)
          ..moveTo(0, -6)
          ..quadraticBezierTo(2, -40, 0, -72)
          ..moveTo(0, -6)
          ..quadraticBezierTo(6, -34, 32, -52)
          ..moveTo(-30, -56)
          ..cubicTo(-46, -52, -42, -74, -30, -56)
          ..cubicTo(-22, -74, -44, -74, -30, -56)
          ..moveTo(0, -72)
          ..cubicTo(-16, -84, 0, -96, 0, -72)
          ..cubicTo(16, -84, 4, -98, 0, -72)
          ..moveTo(32, -52)
          ..cubicTo(28, -72, 50, -72, 32, -52)
          ..cubicTo(52, -58, 50, -36, 32, -52),
        _trazo..color = _brotes,
      )
      ..restore();
  }

  /// Una rama con tres tomates.
  void _tomates(Canvas canvas, Offset inicio) {
    canvas
      ..save()
      ..translate(inicio.dx, inicio.dy)
      ..drawPath(
        Path()
          ..moveTo(-44, -30)
          ..cubicTo(0, -20, 30, -2, 76, 6)
          ..moveTo(-8, -16)
          ..lineTo(-14, 10)
          ..moveTo(36, -1)
          ..lineTo(38, 34)
          ..moveTo(76, 6)
          ..quadraticBezierTo(90, 14, 90, 30),
        _trazo..color = _brotes,
      );
    for (final (centro, radio) in const [
      (Offset(-18, 42), 32.0),
      (Offset(40, 68), 34.0),
      (Offset(92, 54), 24.0),
    ]) {
      canvas.drawCircle(centro, radio, _trazo..color = _tierra);
      final tope = centro - Offset(0, radio);
      canvas.drawPath(
        Path()
          ..moveTo(tope.dx - 14, tope.dy + 10)
          ..quadraticBezierTo(tope.dx - 6, tope.dy + 2, tope.dx, tope.dy)
          ..quadraticBezierTo(
            tope.dx + 6,
            tope.dy + 2,
            tope.dx + 14,
            tope.dy + 10,
          )
          ..moveTo(tope.dx, tope.dy)
          ..lineTo(tope.dx - 2, tope.dy + 13),
        _trazo..color = _brotes,
      );
    }
    canvas.restore();
  }

  /// Un aguacate partido, con su pepa.
  void _aguacate(Canvas canvas, Offset centro) {
    final fuera = Path()
      ..moveTo(0, -78)
      ..cubicTo(26, -78, 26, -34, 40, -8)
      ..cubicTo(70, 46, 40, 76, 0, 76)
      ..cubicTo(-40, 76, -70, 46, -40, -8)
      ..cubicTo(-26, -34, -26, -78, 0, -78)
      ..close();
    canvas
      ..save()
      ..translate(centro.dx, centro.dy)
      ..rotate(-.35)
      ..drawPath(fuera, _trazo)
      ..drawPath(
        fuera.transform(
          (Matrix4.identity()
                ..translateByDouble(0, 3, 0, 1)
                ..scaleByDouble(.82, .84, 1, 1))
              .storage,
        ),
        _trazo..color = _brotes,
      )
      ..drawCircle(const Offset(0, 24), 23, _trazo..color = _tierra)
      ..restore();
  }

  /// Media naranja, con sus gajos, y una hoja.
  void _naranja(Canvas canvas, Offset centro) {
    final p = _trazo..color = _tierra;
    canvas
      ..save()
      ..translate(centro.dx, centro.dy)
      ..drawCircle(Offset.zero, 48, p)
      ..drawCircle(Offset.zero, 40, p)
      ..drawCircle(Offset.zero, 5, p);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + .2;
      final rumbo = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(rumbo * 9, rumbo * 38, p);
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(-30, -38)
          ..cubicTo(-70, -48, -76, -86, -74, -96)
          ..cubicTo(-46, -94, -26, -72, -30, -38)
          ..moveTo(-30, -38)
          ..quadraticBezierTo(-44, -70, -66, -88),
        _trazo..color = _brotes,
      )
      ..restore();
  }

  /// Una cebolla con sus hojas y raíces.
  void _cebolla(Canvas canvas, Offset pie) {
    canvas
      ..save()
      ..translate(pie.dx, pie.dy)
      ..drawPath(
        Path()
          ..moveTo(0, -68)
          ..cubicTo(6, -48, 40, -44, 38, -20)
          ..cubicTo(36, 4, -36, 4, -38, -20)
          ..cubicTo(-40, -44, -6, -48, 0, -68)
          ..close()
          ..moveTo(0, -64)
          ..cubicTo(-20, -44, -22, -18, -12, -3)
          ..moveTo(0, -64)
          ..cubicTo(20, -44, 22, -18, 12, -3)
          // Las raíces.
          ..moveTo(-8, -1)
          ..quadraticBezierTo(-10, 8, -18, 12)
          ..moveTo(0, -1)
          ..lineTo(0, 14)
          ..moveTo(8, -1)
          ..quadraticBezierTo(10, 8, 18, 11),
        _trazo..color = _tierra,
      )
      ..drawPath(
        Path()
          ..moveTo(0, -68)
          ..quadraticBezierTo(-6, -96, -26, -112)
          ..moveTo(0, -68)
          ..quadraticBezierTo(4, -100, 18, -118),
        _trazo
          ..color = _brotes
          ..strokeWidth = 2.2,
      )
      ..restore();
  }

  void _maiz(Canvas canvas) {
    final p = _trazo;
    // La mazorca, inclinada, con sus granos.
    canvas
      ..save()
      ..translate(118, 98)
      ..rotate(.62);
    final mazorca = Path()
      ..moveTo(0, -76)
      ..cubicTo(30, -68, 38, -14, 32, 34)
      ..cubicTo(26, 66, -26, 66, -32, 34)
      ..cubicTo(-38, -14, -30, -68, 0, -76)
      ..close();
    canvas
      ..drawPath(mazorca, p)
      ..save()
      ..clipPath(mazorca);
    for (var i = -9; i <= 9; i++) {
      canvas
        ..drawLine(Offset(-50, i * 13.0 - 30), Offset(50, i * 13.0 + 40), p)
        ..drawLine(Offset(50, i * 13.0 - 30), Offset(-50, i * 13.0 + 40), p);
    }
    canvas
      ..restore()
      ..restore();
    // Las hojas que la envuelven y el tallo.
    canvas.drawPath(
      Path()
        ..moveTo(52, 204)
        ..cubicTo(22, 180, 44, 122, 28, 108)
        ..cubicTo(62, 100, 74, 140, 66, 176)
        ..moveTo(52, 204)
        ..cubicTo(36, 170, 46, 136, 40, 120)
        ..moveTo(52, 204)
        ..cubicTo(100, 186, 126, 112, 178, 98)
        ..cubicTo(154, 116, 162, 150, 132, 176)
        ..cubicTo(108, 198, 82, 200, 52, 204)
        ..moveTo(52, 204)
        ..cubicTo(92, 170, 118, 130, 158, 108)
        ..moveTo(52, 204)
        ..quadraticBezierTo(42, 216, 34, 214)
        ..lineTo(40, 198),
      p,
    );
  }

  /// Una espiga de trigo: el tallo y, en su mitad de arriba, los granos.
  void _espiga(Canvas canvas, Offset base, Offset punta) {
    final p = _trazo..color = _tierra;
    final eje = punta - base;
    final largo = eje.distance;
    canvas
      ..save()
      ..translate(base.dx, base.dy)
      ..rotate(math.atan2(eje.dx, -eje.dy))
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(8, -largo * .4, 0, -largo),
        p,
      );
    const granos = 6;
    for (var i = 0; i < granos; i++) {
      final y = -largo * (.46 + .5 * i / granos);
      for (final lado in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(lado * 20, y - 2, lado * 15, y - 24)
            ..quadraticBezierTo(lado * 1, y - 18, 0, y)
            ..moveTo(lado * 15, y - 24)
            ..lineTo(lado * 21, y - 40),
          p,
        );
      }
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, -largo)
          ..quadraticBezierTo(-9, -largo - 14, 0, -largo - 28)
          ..quadraticBezierTo(9, -largo - 14, 0, -largo),
        p,
      )
      ..restore();
  }

  /// Los hilos sueltos que enlazan los dibujos.
  void _hilos(Canvas canvas, double ancho, double alto) {
    canvas.drawPath(
      Path()
        // Arriba, con un rizo.
        ..moveTo(ancho * .50, 0)
        ..cubicTo(ancho * .56, 40, ancho * .62, 56, ancho * .68, 42)
        ..cubicTo(ancho * .72, 14, ancho * .64, 18, ancho * .66, 46)
        ..cubicTo(ancho * .69, 78, ancho * .78, 76, ancho * .82, 84)
        // Abajo a la izquierda, con otro rizo.
        ..moveTo(0, alto - 170)
        ..cubicTo(50, alto - 120, 90, alto - 116, 112, alto - 138)
        ..cubicTo(130, alto - 170, 92, alto - 172, 106, alto - 140)
        ..cubicTo(120, alto - 108, 150, alto - 100, 176, alto - 92),
      _trazo,
    );
  }

  void _platanos(Canvas canvas, Offset racimo) {
    canvas
      ..save()
      ..translate(racimo.dx, racimo.dy)
      ..drawPath(
        Path()
          // El cabo.
          ..moveTo(-12, 2)
          ..lineTo(-8, -14)
          ..lineTo(14, -10)
          ..lineTo(12, 6)
          // Tres plátanos.
          ..moveTo(-12, 2)
          ..cubicTo(-22, 40, -54, 66, -96, 68)
          ..cubicTo(-108, 68, -108, 82, -94, 84)
          ..cubicTo(-48, 90, -8, 52, 0, 4)
          ..moveTo(-2, 34)
          ..cubicTo(-18, 76, -46, 94, -80, 98)
          ..cubicTo(-92, 100, -90, 114, -78, 114)
          ..cubicTo(-32, 116, 6, 80, 12, 6)
          ..moveTo(4, 62)
          ..cubicTo(-6, 96, -24, 112, -46, 124)
          ..cubicTo(-56, 130, -50, 142, -38, 138)
          ..cubicTo(2, 126, 26, 82, 18, 4)
          // El filo de cada uno.
          ..moveTo(-18, 36)
          ..cubicTo(-38, 62, -62, 76, -90, 76)
          ..moveTo(-6, 66)
          ..cubicTo(-24, 92, -48, 106, -74, 106),
        _trazo..color = _tierra,
      )
      ..restore();
  }

  /// Las lomas aradas del pie.
  void _surcos(Canvas canvas, double ancho, double alto) {
    final p = _trazo..strokeWidth = 1.3;
    for (var i = 0; i < 6; i++) {
      // La loma de la izquierda y, por delante, la de la derecha.
      canvas
        ..drawPath(
          Path()
            ..moveTo(0, alto - 118 + i * 22)
            ..cubicTo(
              ancho * .24,
              alto - 126 + i * 22,
              ancho * .46,
              alto - 84 + i * 24,
              ancho * .62,
              alto - 34 + i * 26,
            ),
          p,
        )
        ..drawPath(
          Path()
            ..moveTo(ancho * (.16 + i * .10), alto)
            ..cubicTo(
              ancho * (.40 + i * .09),
              alto - 108 + i * 17,
              ancho * (.70 + i * .05),
              alto - 122 + i * 21,
              ancho,
              alto - 112 + i * 21,
            ),
          p,
        );
    }
  }

  void _brote(Canvas canvas, Offset pie) {
    canvas
      ..save()
      ..translate(pie.dx, pie.dy)
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-4, -26, 2, -46)
          ..moveTo(0, -30)
          ..cubicTo(-30, -26, -36, -46, -34, -52)
          ..cubicTo(-10, -56, 0, -44, 0, -30)
          ..moveTo(2, -46)
          ..cubicTo(0, -70, 22, -78, 34, -76)
          ..cubicTo(34, -56, 20, -44, 2, -46)
          // El montoncito de tierra.
          ..moveTo(-30, 6)
          ..quadraticBezierTo(-22, -8, -8, -1)
          ..quadraticBezierTo(2, -10, 12, -1)
          ..quadraticBezierTo(28, -6, 32, 6),
        _trazo
          ..color = _brotes
          ..strokeWidth = 2.2,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Campo anterior) => anterior.registro != registro;
}
