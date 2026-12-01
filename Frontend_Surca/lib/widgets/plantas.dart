import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

// Montes del primer plano de la bienvenida, dibujados para Surca. Todas las
// plantas nacen en (0, 0) y crecen hacia arriba.

/// Un grupo de plantas que se mece junto.
class Monte {
  const Monte(this.x, this.alto, this.ancho, this.dibujar);

  /// Dónde nace, como parte del ancho de la pantalla.
  final double x;

  /// Alto y medio ancho que ocupa, en puntos.
  final double alto;
  final double ancho;
  final void Function(Canvas) dibujar;
}

const _hondo = ColoresMarca.plantaHonda;
const _medio = ColoresMarca.plantaMedia;
const _claro = ColoresMarca.plantaClara;
const _palido = ColoresMarca.plantaPalida;
const _paja = ColoresMarca.plantaPaja;

Paint _relleno(Color color) => Paint()..color = color;

Paint _linea(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round;

/// Tallo curvo. Devuelve sus medidas para colgarle hojas.
Path _tallo(Canvas canvas, Offset punta, double dobla, Color color, double g) {
  final tallo = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(
      punta.dx * .1 - dobla,
      punta.dy * .6,
      punta.dx,
      punta.dy,
    );
  canvas.drawPath(tallo, _linea(color, g));
  return tallo;
}

/// Hoja ancha con nervaduras claras.
void _hoja(
  Canvas canvas,
  Offset base,
  double angulo,
  double largo,
  Color color, [
  double ancho = .27,
]) {
  final forma = Path()
    ..cubicTo(
      largo * .18,
      -largo * ancho * 1.45,
      largo * .66,
      -largo * ancho * 1.15,
      largo,
      0,
    )
    ..cubicTo(
      largo * .70,
      largo * ancho,
      largo * .22,
      largo * ancho * 1.35,
      0,
      0,
    )
    ..close();
  final vena = _linea(ColoresMarca.venaHoja, math.max(.7, largo * .018));
  canvas
    ..save()
    ..translate(base.dx, base.dy)
    ..rotate(angulo)
    ..drawPath(forma, _relleno(color))
    ..drawLine(Offset(largo * .05, 0), Offset(largo * .84, 0), vena);
  for (var x = .22; x < .70; x += .15) {
    final alto = largo * ancho * .68;
    canvas
      ..drawLine(Offset(largo * x, 0), Offset(largo * (x + .17), -alto), vena)
      ..drawLine(Offset(largo * x, 0), Offset(largo * (x + .17), alto), vena);
  }
  canvas.restore();
}

/// Arbusto: un tallo con hojas grandes a los dos lados.
void arbusto(
  Canvas canvas,
  double alto,
  double inclina, {
  double hoja = .34,
  Color color = _medio,
  Color otro = _claro,
}) {
  final tallo = _tallo(
    canvas,
    Offset(alto * inclina, -alto * .86),
    alto * inclina * .3,
    _hondo,
    alto * .022,
  );
  final medida = tallo.computeMetrics().first;
  const hojas = 6;
  for (var i = 0; i <= hojas; i++) {
    final avance = .22 + .78 * i / hojas;
    final t = medida.getTangentForOffset(medida.length * avance)!;
    final giro = i == hojas ? 0.0 : (i.isEven ? .9 : -.9);
    _hoja(
      canvas,
      t.position,
      math.atan2(t.vector.dy, t.vector.dx) + giro,
      alto * hoja * (1.1 - avance * .45),
      i.isEven ? color : otro,
    );
  }
}

/// Helecho: muchas hojitas angostas que se achican hacia la punta.
void helecho(
  Canvas canvas,
  double alto,
  double inclina, [
  Color color = _claro,
]) {
  final tallo = _tallo(
    canvas,
    Offset(alto * inclina, -alto),
    -alto * inclina * .5,
    color,
    1.4,
  );
  final medida = tallo.computeMetrics().first;
  for (var avance = .14; avance < .98; avance += .075) {
    final t = medida.getTangentForOffset(medida.length * avance)!;
    final rumbo = math.atan2(t.vector.dy, t.vector.dx);
    final largo = alto * .27 * (1 - avance * .75);
    for (final lado in const [-1.0, 1.0]) {
      _hoja(canvas, t.position, rumbo + lado * 1.05, largo, color, .2);
    }
  }
}

/// Trébol de tres hojas en forma de corazón.
void trebol(
  Canvas canvas,
  double alto,
  double inclina, [
  Color color = _claro,
]) {
  final centro = Offset(alto * inclina, -alto * .72);
  _tallo(canvas, centro, alto * .06, _medio, 1.6);
  final r = alto * .27;
  for (var i = 0; i < 3; i++) {
    canvas
      ..save()
      ..translate(centro.dx, centro.dy)
      ..rotate(i * 2 * math.pi / 3 - math.pi / 2 + inclina)
      ..drawPath(
        Path()
          ..cubicTo(r * .35, -r * .75, r * 1.25, -r * .62, r * .94, 0)
          ..cubicTo(r * 1.25, r * .62, r * .35, r * .75, 0, 0)
          ..close(),
        _relleno(color),
      )
      ..drawLine(Offset.zero, Offset(r * .72, 0), _linea(_palido, .9))
      ..restore();
  }
}

/// Ramillete de flores pequeñas abierto como sombrilla.
void ramillete(Canvas canvas, double alto, double inclina) {
  final punta = Offset(alto * inclina, -alto * .9);
  _tallo(canvas, punta, alto * .08, _palido, 1.3);
  for (final (centro, tam) in [
    (punta, 1.0),
    (Offset(punta.dx * .4 + alto * .17, -alto * .62), .75),
  ]) {
    final nace = centro + Offset(0, alto * .12 * tam);
    if (tam < 1) {
      canvas.drawLine(
        Offset(punta.dx * .25, -alto * .44),
        nace,
        _linea(_palido, 1.1),
      );
    }
    for (var i = -3; i <= 3; i++) {
      final fin =
          centro + Offset(i * alto * .042 * tam, i.abs() * alto * .016 * tam);
      canvas
        ..drawLine(nace, fin, _linea(_palido, .9))
        ..drawCircle(fin, alto * .017 * tam + .6, _relleno(_paja));
    }
  }
}

/// Ramita con frutitos redondos.
void frutitos(Canvas canvas, double alto, double inclina) {
  final tallo = _tallo(
    canvas,
    Offset(alto * inclina, -alto),
    alto * .1,
    _palido,
    1.2,
  );
  final medida = tallo.computeMetrics().first;
  for (var i = 0; i < 9; i++) {
    final t = medida.getTangentForOffset(medida.length * (.35 + i * .08))!;
    final lado = i.isEven ? 1.0 : -1.0;
    final fin =
        t.position + Offset(lado * alto * .09, -alto * .03 + (i % 3) * 2);
    canvas
      ..drawLine(t.position, fin, _linea(_palido, .9))
      ..drawCircle(fin, 2.4, _relleno(_paja));
  }
}

/// Manojo de pasto.
void pasto(Canvas canvas, double alto, [bool claro = false]) {
  for (var i = -4; i <= 4; i++) {
    final largo = alto * (1 - i.abs() * .1);
    final punta = Offset(i * alto * .2, -largo);
    canvas.drawPath(
      Path()
        ..moveTo(i * 2.2 - 2.6, 0)
        ..quadraticBezierTo(i * alto * .04 - 3, -largo * .7, punta.dx, punta.dy)
        ..quadraticBezierTo(i * alto * .11 + 4, -largo * .55, i * 2.2 + 2.6, 0)
        ..close(),
      _relleno(i.isEven == claro ? _claro : _hondo),
    );
  }
}

/// Los montes de abajo: altos en los lados y bajos al centro, para no tapar el
/// botón.
List<Monte> montes(double h) => [
  // Izquierda.
  Monte(.00, h * .24, h * .16, (c) {
    arbusto(c, h * .24, .22);
  }),
  Monte(.09, h * .16, h * .12, (c) {
    ramillete(c, h * .16, -.12);
    arbusto(c, h * .10, .55, color: _hondo, otro: _medio);
  }),
  Monte(.22, h * .15, h * .10, (c) {
    arbusto(c, h * .15, .08, hoja: .30, color: _claro, otro: _palido);
  }),
  Monte(.33, h * .095, h * .09, (c) {
    trebol(c, h * .095, -.18);
    trebol(c, h * .062, .45, _medio);
  }),
  // Centro.
  Monte(.45, h * .08, h * .08, (c) {
    trebol(c, h * .072, .10, _palido);
    helecho(c, h * .058, -.65, _medio);
  }),
  Monte(.60, h * .095, h * .08, (c) {
    helecho(c, h * .095, .12);
    helecho(c, h * .062, -.55, _medio);
  }),
  // Derecha.
  Monte(.74, h * .13, h * .10, (c) {
    arbusto(c, h * .12, -.12, hoja: .36, color: _claro, otro: _palido);
    helecho(c, h * .08, -.6, _medio);
  }),
  Monte(.91, h * .17, h * .12, (c) {
    frutitos(c, h * .17, .10);
    arbusto(c, h * .12, -.5, color: _hondo, otro: _medio);
  }),
  Monte(1.0, h * .25, h * .16, (c) {
    arbusto(c, h * .25, -.22);
  }),
  // Pasto por delante de todo.
  for (var i = 0; i <= 12; i++)
    Monte(i / 12, 24 + (i % 3) * 9 + ((i - 6).abs() * 3), 48, (c) {
      pasto(c, 24 + (i % 3) * 9 + ((i - 6).abs() * 3), i.isEven);
    }),
];
