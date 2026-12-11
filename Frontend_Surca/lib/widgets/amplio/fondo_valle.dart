import 'dart:math' as math;

import 'package:flutter/material.dart';

/// La finca al atardecer, en ilustración plana, para el ingreso en
/// computadora: cielo con sol, nubes y aves, casas, sembríos en surcos y dos
/// agricultores cosechando. Todo está dibujado aquí. El centro queda
/// despejado porque lo tapa la tarjeta.
class FondoValle extends StatelessWidget {
  const FondoValle({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(size: Size.infinite, painter: _PintorFinca()),
  );
}

// Colores de la ilustración: verdes de la marca, tierra, durazno y crema.
const _cielo = Color(0xFFF7B093);
const _horizonte = Color(0xFFFCDCC2);
const _nube = Color(0xFFFCF1DF);
const _montaClaro = Color(0xFF82B584);
const _monte = Color(0xFF2C6A50);
const _pino = Color(0xFF17402F);
const _pasto = Color(0xFF8CBC81);
const _surcoOscuro = Color(0xFF276B53);
const _huerto = Color(0xFF1D4B3A);
const _surcoClaro = Color(0xFFA9D6A2);
const _campo = Color(0xFF4F9067);
const _arena = Color(0xFFF2CBA0);
const _camino = Color(0xFFFBE8C9);
const _terracota = Color(0xFFEE8E70);
const _rojo = Color(0xFFD9604B);
const _naranja = Color(0xFFE8854A);
const _azul = Color(0xFF55819A);
const _marino = Color(0xFF263448);
const _piel = Color(0xFFF0B48C);

class _PintorFinca extends CustomPainter {
  const _PintorFinca();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Medida de los dibujos, para que no se estiren con el ancho.
    final u = h / 720;
    Offset p(double x, double y) => Offset(w * x, h * y);
    Paint color(Color c) => Paint()..color = c;

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_cielo, _horizonte],
          stops: [0, .62],
        ).createShader(Offset.zero & size),
    );

    // Sol, nubes y aves.
    canvas.drawCircle(p(.79, .27), 70 * u, color(_nube));
    for (final (x, y, ancho) in const [
      (.11, .17, 210.0),
      (.28, .33, 110.0),
      (.72, .12, 120.0),
      (.93, .20, 220.0),
      (.045, .39, 100.0),
    ]) {
      _nubePlana(canvas, p(x, y), ancho * u);
    }
    for (final (x, y, ancho) in const [
      (.235, .115, 46.0),
      (.268, .150, 30.0),
      (.215, .185, 30.0),
      (.700, .290, 44.0),
    ]) {
      _ave(canvas, p(x, y), ancho * u);
    }

    /// Un terreno: su borde de arriba y todo lo que queda debajo.
    Path terreno(List<Offset> borde) {
      final camino = Path()..moveTo(borde.first.dx, borde.first.dy);
      // El borde pasa suave por los puntos dados.
      for (var i = 1; i < borde.length; i++) {
        final a = borde[i - 1];
        final b = borde[i];
        final medio = (a.dx + b.dx) / 2;
        camino.cubicTo(medio, a.dy, medio, b.dy, b.dx, b.dy);
      }
      return camino
        ..lineTo(borde.last.dx, h)
        ..lineTo(borde.first.dx, h)
        ..close();
    }

    // Montes del fondo.
    canvas
      ..drawPath(
        terreno([p(0, .55), p(.30, .60), p(.62, .50), p(.80, .56), p(1, .50)]),
        color(_montaClaro),
      )
      ..drawPath(
        terreno([p(0, .52), p(.13, .46), p(.46, .62), p(1, .80)]),
        color(_monte),
      )
      ..drawPath(terreno([p(.55, .66), p(.90, .45), p(1, .47)]), color(_monte));

    // Cipreses de la izquierda y casa pequeña.
    for (final (x, y, alto) in const [
      (.035, .66, 140.0),
      (.068, .65, 175.0),
      (.103, .65, 150.0),
    ]) {
      canvas.drawPath(_cipres(p(x, y), alto * u), color(_pino));
    }
    _casa(canvas, p(.215, .625), u);

    // Granero y loma de arena.
    _granero(canvas, p(.845, .575), u);
    canvas.drawPath(
      terreno([p(.50, .72), p(.82, .555), p(1, .63)]),
      color(_arena),
    );

    // Árboles en fila sobre el huerto.
    for (final (x, y, alto, largo) in const [
      (.715, .665, 70.0, false),
      (.755, .660, 150.0, true),
      (.790, .658, 135.0, true),
      (.865, .660, 66.0, false),
      (.915, .666, 66.0, false),
      (.965, .674, 66.0, false),
    ]) {
      _arbol(canvas, p(x, y), alto * u, largo: largo);
    }

    // Pasto de la izquierda, con surcos que bajan abriéndose.
    final pasto = terreno([p(0, .66), p(.22, .625), p(.50, .69), p(.72, .82)]);
    canvas.drawPath(pasto, color(_pasto));
    _surcos(
      canvas,
      pasto,
      [
        for (var i = 0; i < 13; i++)
          (p(-.02 + i * .042, .65), p(i * .062, .90)),
      ],
      _surcoOscuro,
      7 * u,
    );

    // Huerto oscuro de la derecha.
    final huerto = terreno([
      p(.34, .90),
      p(.66, .70),
      p(.86, .665),
      p(1, .675),
    ]);
    canvas.drawPath(huerto, color(_huerto));
    _surcos(
      canvas,
      huerto,
      [
        for (var i = 0; i < 11; i++)
          (p(.66 + i * .038, .675), p(.68 + i * .068, .92)),
      ],
      _campo,
      7 * u,
    );

    // Sendero entre los dos sembríos.
    canvas.drawPath(
      Path()
        ..moveTo(w * .815, h * .668)
        ..cubicTo(w * .75, h * .77, w * .66, h * .78, w * .56, h * .93)
        ..lineTo(w * .62, h * .93)
        ..cubicTo(w * .70, h * .80, w * .78, h * .79, w * .835, h * .668)
        ..close(),
      color(_camino),
    );

    // Parcela de arena con matas, adelante a la derecha.
    canvas.drawPath(
      terreno([p(.50, .98), p(.72, .805), p(1, .815)]),
      color(_arena),
    );
    for (var fila = 0; fila < 9; fila++) {
      final arriba = p(.715 + fila * .033, .835);
      final abajo = p(.70 + fila * .043, .945);
      for (var i = 0; i < 4; i++) {
        final t = i / 3;
        final centro = Offset.lerp(arriba, abajo, t)!;
        canvas
          ..save()
          ..translate(centro.dx, centro.dy)
          ..rotate(i.isEven ? .5 : -.5)
          ..drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: (15 + 9 * t) * u,
              height: (22 + 9 * t) * u,
            ),
            color(_surcoOscuro),
          )
          ..restore();
      }
    }

    // Bordes de camino: una franja crema y otra de tierra.
    canvas
      ..drawPath(
        terreno([p(0, .785), p(.20, .79), p(.50, .875), p(.80, 1.02)]),
        color(_camino),
      )
      ..drawPath(
        terreno([p(0, .812), p(.20, .82), p(.50, .91), p(.76, 1.04)]),
        color(_terracota),
      );

    // Sembrío de adelante.
    final frente = terreno([
      p(0, .865),
      p(.20, .868),
      p(.46, .955),
      p(.66, 1.05),
    ]);
    canvas.drawPath(frente, color(_campo));
    _surcos(
      canvas,
      frente,
      [
        for (var i = 0; i < 12; i++)
          (p(.05 + i * .045, .85 + i * .008), p(-.22 + i * .074, 1.04)),
      ],
      _surcoClaro,
      6 * u,
    );

    // Esquina oscura de la derecha.
    final esquina = terreno([p(.58, 1.02), p(.80, .945), p(1, .93)]);
    canvas.drawPath(esquina, color(_huerto));
    _surcos(
      canvas,
      esquina,
      [
        for (var i = 0; i < 8; i++)
          (p(.69 + i * .045, .93), p(.74 + i * .066, 1.05)),
      ],
      _montaClaro,
      7 * u,
    );

    // Los agricultores y sus canastas.
    _agricultor(canvas, p(.19, .85), 2.05 * u, camisa: _nube, fruta: _rojo);
    _agricultor(
      canvas,
      p(.76, .80),
      1.4 * u,
      camisa: _terracota,
      fruta: _naranja,
      sombrero: _nube,
      haciaLaDerecha: true,
    );
  }

  /// Nube de base recta con una cúpula en el medio.
  void _nubePlana(Canvas canvas, Offset base, double ancho) {
    final pintura = Paint()..color = _nube;
    final alto = ancho * .11;
    canvas
      ..drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(base.dx - ancho / 2, base.dy - alto, ancho, alto),
          topLeft: Radius.circular(alto / 2),
          topRight: Radius.circular(alto / 2),
        ),
        pintura,
      )
      ..drawArc(
        Rect.fromCircle(center: base.translate(0, -alto), radius: ancho * .2),
        math.pi,
        math.pi,
        true,
        pintura,
      );
  }

  void _ave(Canvas canvas, Offset c, double ancho) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - ancho / 2, c.dy)
        ..quadraticBezierTo(
          c.dx - ancho * .2,
          c.dy - ancho * .26,
          c.dx,
          c.dy + ancho * .08,
        )
        ..quadraticBezierTo(
          c.dx + ancho * .2,
          c.dy - ancho * .34,
          c.dx + ancho / 2,
          c.dy - ancho * .16,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ancho * .09
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = _marino,
    );
  }

  /// Líneas curvas de sembrío dentro de un terreno.
  void _surcos(
    Canvas canvas,
    Path terreno,
    List<(Offset, Offset)> lineas,
    Color color,
    double grueso,
  ) {
    canvas
      ..save()
      ..clipPath(terreno);
    final pintura = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grueso
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (final (desde, hasta) in lineas) {
      final inicio = desde.translate(0, grueso * 2);
      canvas.drawPath(
        Path()
          ..moveTo(inicio.dx, inicio.dy)
          ..quadraticBezierTo(
            inicio.dx + (hasta.dx - inicio.dx) * .35,
            inicio.dy + (hasta.dy - inicio.dy) * .55,
            hasta.dx,
            hasta.dy,
          ),
        pintura,
      );
    }
    canvas.restore();
  }

  Path _cipres(Offset pie, double alto) {
    final medio = alto * .14;
    return Path()
      ..moveTo(pie.dx - medio, pie.dy)
      ..quadraticBezierTo(
        pie.dx - medio * .8,
        pie.dy - alto * .8,
        pie.dx,
        pie.dy - alto,
      )
      ..quadraticBezierTo(
        pie.dx + medio * .8,
        pie.dy - alto * .8,
        pie.dx + medio,
        pie.dy,
      )
      ..close();
  }

  /// Árbol de tronco delgado con copa redonda o alargada.
  void _arbol(Canvas canvas, Offset pie, double alto, {required bool largo}) {
    canvas.drawLine(
      pie,
      pie.translate(0, -alto * .5),
      Paint()
        ..strokeWidth = alto * (largo ? .035 : .07)
        ..color = _pino,
    );
    final ancho = largo ? alto * .27 : alto * .55;
    final copa = Rect.fromLTWH(
      pie.dx - ancho / 2,
      pie.dy - alto,
      ancho,
      largo ? alto * .75 : ancho,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(copa, Radius.circular(ancho / 2)),
      Paint()..color = largo ? _huerto : _campo,
    );
  }

  void _casa(Canvas canvas, Offset pie, double u) {
    Paint c(Color color) => Paint()..color = color;
    canvas
      ..save()
      ..translate(pie.dx, pie.dy)
      ..scale(u)
      ..drawRect(const Rect.fromLTRB(-80, -52, 14, 20), c(_huerto))
      ..drawPath(
        Path()..addPolygon(const [
          Offset(-82, -52),
          Offset(-46, -96),
          Offset(48, -96),
          Offset(14, -52),
        ], true),
        c(_rojo),
      )
      ..drawPath(
        Path()..addPolygon(const [
          Offset(14, 20),
          Offset(14, -52),
          Offset(48, -96),
          Offset(82, -52),
          Offset(82, 20),
        ], true),
        c(_nube),
      )
      ..drawRect(const Rect.fromLTWH(37, -32, 22, 52), c(_pino))
      ..drawRect(const Rect.fromLTWH(41, -68, 14, 14), c(_pino))
      ..drawRect(const Rect.fromLTWH(-62, -34, 18, 18), c(_nube))
      ..drawRect(const Rect.fromLTWH(-28, -34, 18, 18), c(_nube))
      ..restore();
  }

  void _granero(Canvas canvas, Offset pie, double u) {
    Paint c(Color color) => Paint()..color = color;
    canvas
      ..save()
      ..translate(pie.dx, pie.dy)
      ..scale(u)
      ..drawRect(const Rect.fromLTWH(46, -150, 12, 36), c(_marino))
      ..drawRect(const Rect.fromLTRB(10, -78, 78, 30), c(_nube))
      ..drawPath(
        Path()..addPolygon(const [
          Offset(10, -78),
          Offset(-26, -132),
          Offset(52, -132),
          Offset(80, -78),
        ], true),
        c(_azul),
      )
      ..drawPath(
        Path()..addPolygon(const [
          Offset(-62, 30),
          Offset(-62, -80),
          Offset(-26, -132),
          Offset(10, -80),
          Offset(10, 30),
        ], true),
        c(_rojo),
      )
      ..drawRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTWH(-42, -56, 32, 86),
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
        ),
        c(_marino),
      )
      ..drawCircle(const Offset(-26, -90), 9, c(_nube))
      ..restore();
  }

  /// Agricultor de sombrero que echa la cosecha en su canasta. Mide unas 100
  /// unidades de alto y los pies quedan en [pie].
  void _agricultor(
    Canvas canvas,
    Offset pie,
    double escala, {
    required Color camisa,
    required Color fruta,
    Color sombrero = _arena,
    bool haciaLaDerecha = false,
  }) {
    Paint c(Color color) => Paint()..color = color;
    Paint trazo(Color color, double grueso) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grueso
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    canvas
      ..save()
      ..translate(pie.dx, pie.dy)
      ..scale(haciaLaDerecha ? -escala : escala, escala)
      // Sombra en el suelo.
      ..drawOval(
        const Rect.fromLTWH(-52, -4, 74, 9),
        c(_pino.withValues(alpha: .35)),
      );
    // Botas y pantalón.
    for (final x in const [-12.0, 4.0]) {
      canvas
        ..drawRect(Rect.fromLTWH(x, -17, 9, 17), c(_marino))
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 5, -6, 14, 6),
            const Radius.circular(3),
          ),
          c(_marino),
        );
    }
    canvas
      ..drawPath(
        Path()..addPolygon(const [
          Offset(-11, -52),
          Offset(11, -52),
          Offset(14, -15),
          Offset(4, -15),
          Offset(0, -40),
          Offset(-3, -15),
          Offset(-13, -15),
        ], true),
        c(_azul),
      )
      // Camisa y peto.
      ..drawPath(
        Path()
          ..moveTo(-11, -50)
          ..quadraticBezierTo(-17, -72, -7, -79)
          ..quadraticBezierTo(4, -83, 11, -75)
          ..quadraticBezierTo(17, -64, 11, -50)
          ..close(),
        c(camisa),
      )
      ..drawRect(const Rect.fromLTRB(-8, -64, 5, -50), c(_azul))
      ..drawLine(const Offset(-6, -64), const Offset(-9, -78), trazo(_azul, 3))
      ..drawLine(const Offset(3, -64), const Offset(5, -79), trazo(_azul, 3))
      // Brazo hacia la canasta.
      ..drawLine(const Offset(2, -73), const Offset(-10, -57), trazo(camisa, 8))
      ..drawLine(
        const Offset(-10, -57),
        const Offset(-27, -40),
        trazo(_piel, 5),
      )
      ..drawCircle(const Offset(-30, -37), 5, c(fruta))
      // Cabeza y sombrero.
      ..drawCircle(const Offset(-5, -86), 7.5, c(_piel))
      ..drawArc(
        Rect.fromCircle(center: const Offset(-4, -87), radius: 8),
        -math.pi * .55,
        math.pi * .9,
        true,
        c(_marino),
      )
      ..drawRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTRB(-12, -101, 4, -91),
          topLeft: const Radius.circular(7),
          topRight: const Radius.circular(7),
        ),
        c(sombrero),
      )
      ..drawOval(const Rect.fromLTRB(-21, -94, 12, -89), c(sombrero))
      ..drawRect(const Rect.fromLTRB(-12, -95, 4, -92), c(_surcoOscuro));
    // Canasta con la cosecha.
    for (final (x, y) in const [
      (-40.0, -23.0),
      (-31.0, -26.0),
      (-23.0, -23.0),
    ]) {
      canvas
        ..drawCircle(Offset(x, y), 6.5, c(fruta))
        ..drawLine(
          Offset(x, y - 6),
          Offset(x + 4, y - 9),
          trazo(_surcoOscuro, 2.5),
        );
    }
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(-47, -20),
        Offset(-17, -20),
        Offset(-21, 1),
        Offset(-43, 1),
      ], true),
      c(_marino),
    );
    for (final x in const [-40.0, -32.0, -24.0]) {
      canvas.drawLine(Offset(x, -19), Offset(x, 0), trazo(_arena, .9));
    }
    canvas
      ..drawLine(
        const Offset(-45, -10),
        const Offset(-19, -10),
        trazo(_arena, 1),
      )
      ..drawLine(
        const Offset(-47, -20),
        const Offset(-17, -20),
        trazo(_azul, 4),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_PintorFinca anterior) => false;
}
