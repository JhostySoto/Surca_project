import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Galletas de campo con granero, cercas, trigo, vaca y oveja. Es un dibujo
/// propio para el aviso de cookies.
class IlustracionCookies extends StatelessWidget {
  const IlustracionCookies({super.key, required this.alto});

  final double alto;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: alto,
        width: double.infinity,
        child: const FittedBox(
          child: SizedBox(
            width: 340,
            height: 180,
            child: CustomPaint(painter: _Pintor()),
          ),
        ),
      ),
    );
  }
}

class _Pintor extends CustomPainter {
  const _Pintor();

  static const _linea = Color(0xFF7A5230);
  static const _masa = Color(0xFFDDA55A);
  static const _masaClara = Color(0xFFEDC07A);
  static const _chip = Color(0xFF5C3A20);
  static const _madera = Color(0xFFB98B5E);
  static const _hoja = Color(0xFF7FA66A);
  static const _trigo = Color(0xFFCB9B4A);
  static const _lana = Color(0xFFF4EAD5);
  static const _cafeVaca = Color(0xFF9A6440);

  Paint _relleno(Color c) => Paint()..color = c;

  Paint _trazo(Color c, [double grosor = 1.4]) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = grosor
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _figura(Canvas canvas, Path path, Color color) {
    canvas.drawPath(path, _relleno(color));
    canvas.drawPath(path, _trazo(_linea));
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Suelo y loma del granero.
    canvas.drawOval(
      const Rect.fromLTWH(30, 140, 280, 34),
      _relleno(const Color(0x33A9BF8E)),
    );
    canvas.drawOval(
      const Rect.fromLTWH(225, 62, 112, 26),
      _relleno(const Color(0x55A9BF8E)),
    );
    _granero(canvas);
    _cerca(canvas, const Offset(16, 90), 4);
    _cerca(canvas, const Offset(258, 82), 4);
    _espiga(canvas, const Offset(58, 96), -0.16, 62);
    _espiga(canvas, const Offset(72, 96), 0.12, 70);

    _galleta(canvas, const Offset(110, 108), 30, 1);
    _galleta(canvas, const Offset(236, 106), 30, 2);
    _galleta(canvas, const Offset(156, 66), 38, 3);
    _brote(canvas);
    _galleta(canvas, const Offset(198, 90), 38, 4);
    _galleta(canvas, const Offset(204, 138), 31, 5);
    _galleta(canvas, const Offset(148, 122), 42, 6, chips: 3);
    _espiga(canvas, const Offset(140, 146), 0.35, 46);

    _vaca(canvas);
    _oveja(canvas);
    for (final p in const [
      Offset(44, 164),
      Offset(112, 166),
      Offset(236, 170),
      Offset(306, 152),
    ]) {
      for (var i = -1; i <= 1; i++) {
        canvas.drawLine(p, p + Offset(i * 4, -8), _trazo(_hoja));
      }
    }
    canvas.drawCircle(const Offset(168, 170), 3, _relleno(_masa));
    canvas.drawCircle(const Offset(182, 175), 2, _relleno(_masa));
  }

  void _galleta(
    Canvas canvas,
    Offset centro,
    double radio,
    int semilla, {
    int chips = 6,
  }) {
    final azar = math.Random(semilla);
    // Borde irregular, como horneada en casa.
    final borde = Path();
    const lados = 14;
    Offset punto(double i, double r) {
      final angulo = i / lados * 2 * math.pi;
      return centro + Offset(math.cos(angulo) * r, math.sin(angulo) * r * 0.92);
    }

    borde.moveTo(punto(0, radio).dx, punto(0, radio).dy);
    for (var i = 0; i < lados; i++) {
      final control = punto(i + 0.5, radio * (1.03 + azar.nextDouble() * 0.05));
      final fin = punto(i + 1, radio);
      borde.quadraticBezierTo(control.dx, control.dy, fin.dx, fin.dy);
    }
    borde.close();
    _figura(canvas, borde, _masa);
    canvas.drawOval(
      Rect.fromCircle(
        center: centro - Offset(radio * 0.1, radio * 0.14),
        radius: radio * 0.7,
      ),
      _relleno(_masaClara),
    );
    for (var i = 0; i < chips; i++) {
      final angulo = i / chips * 2 * math.pi + azar.nextDouble();
      final lejos = radio * (0.5 + azar.nextDouble() * 0.22);
      final p = centro + Offset(math.cos(angulo), math.sin(angulo)) * lejos;
      canvas.drawOval(
        Rect.fromCenter(center: p, width: radio * 0.2, height: radio * 0.16),
        _relleno(_chip),
      );
      canvas.drawCircle(
        p + Offset(radio * 0.22, radio * 0.1),
        radio * 0.045,
        _relleno(_lana),
      );
    }
  }

  void _brote(Canvas canvas) {
    const base = Offset(176, 46);
    canvas.drawLine(base, const Offset(176, 18), _trazo(_hoja, 3));
    for (final lado in [-1.0, 1.0]) {
      final hoja = Path()
        ..moveTo(176, 24)
        ..quadraticBezierTo(176 + lado * 6, 4, 176 + lado * 26, 8)
        ..quadraticBezierTo(176 + lado * 20, 28, 176, 24);
      _figura(canvas, hoja, _hoja);
    }
  }

  void _espiga(Canvas canvas, Offset base, double giro, double largo) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(giro);
    canvas.drawLine(Offset.zero, Offset(0, -largo), _trazo(_trigo, 1.8));
    for (var i = 0; i < 4; i++) {
      final y = -largo + 6 + i * 8.0;
      for (final lado in [-1.0, 1.0]) {
        canvas.save();
        canvas.translate(lado * 4, y);
        canvas.rotate(lado * 0.6);
        const grano = Rect.fromLTWH(-2.8, -6, 5.6, 12);
        canvas.drawOval(grano, _relleno(_trigo));
        canvas.drawOval(grano, _trazo(_linea, 0.8));
        canvas.restore();
      }
    }
    canvas.restore();
  }

  void _granero(Canvas canvas) {
    final pared = Path()..addRect(const Rect.fromLTWH(254, 40, 54, 36));
    _figura(canvas, pared, const Color(0xFFDDBB8C));
    final techo = Path()
      ..moveTo(249, 42)
      ..lineTo(260, 24)
      ..lineTo(281, 14)
      ..lineTo(302, 24)
      ..lineTo(313, 42)
      ..close();
    _figura(canvas, techo, const Color(0xFF9C6B47));
    final puerta = Path()..addRect(const Rect.fromLTWH(271, 52, 20, 24));
    _figura(canvas, puerta, _madera);
    canvas.drawLine(
      const Offset(271, 52),
      const Offset(291, 76),
      _trazo(_linea, 1),
    );
    canvas.drawLine(
      const Offset(291, 52),
      const Offset(271, 76),
      _trazo(_linea, 1),
    );
    canvas.drawRect(
      const Rect.fromLTWH(276, 30, 10, 10),
      _relleno(const Color(0xFF6B4A30)),
    );
  }

  void _cerca(Canvas canvas, Offset origen, int postes) {
    for (final y in [10.0, 22.0]) {
      final tabla = Path()
        ..addRect(
          Rect.fromLTWH(origen.dx - 4, origen.dy + y, postes * 18.0, 4.5),
        );
      _figura(canvas, tabla, _madera);
    }
    for (var i = 0; i < postes; i++) {
      final poste = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(origen.dx + i * 18, origen.dy, 6, 36),
            const Radius.circular(3),
          ),
        );
      _figura(canvas, poste, _madera);
    }
  }

  void _pata(Canvas canvas, double x, double y, Color color) {
    final pata = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, 6, 20),
          const Radius.circular(3),
        ),
      );
    _figura(canvas, pata, color);
  }

  void _vaca(Canvas canvas) {
    const piel = Color(0xFFF7F0E3);
    for (final x in [42.0, 53.0, 78.0, 88.0]) {
      _pata(canvas, x, 144, piel);
    }
    final cuerpo = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(36, 123, 62, 32),
          const Radius.circular(15),
        ),
      );
    _figura(canvas, cuerpo, piel);
    canvas.drawOval(const Rect.fromLTWH(45, 126, 22, 16), _relleno(_cafeVaca));
    canvas.drawOval(const Rect.fromLTWH(73, 137, 17, 13), _relleno(_cafeVaca));
    canvas.drawLine(
      const Offset(37, 132),
      const Offset(30, 152),
      _trazo(_linea),
    );
    // Cabeza agachada, pastando.
    canvas.save();
    canvas.translate(102, 142);
    canvas.rotate(-0.35);
    final cabeza = Path()..addOval(const Rect.fromLTWH(-10, -12, 21, 29));
    _figura(canvas, cabeza, _cafeVaca);
    final hocico = Path()..addOval(const Rect.fromLTWH(-9, 9, 19, 12));
    _figura(canvas, hocico, const Color(0xFFE8B4A0));
    canvas.drawCircle(const Offset(-3, -1), 1.6, _relleno(_chip));
    canvas.drawCircle(const Offset(5, -1), 1.6, _relleno(_chip));
    canvas.drawLine(
      const Offset(-8, -9),
      const Offset(-16, -12),
      _trazo(_linea, 2.5),
    );
    canvas.drawLine(
      const Offset(9, -9),
      const Offset(17, -12),
      _trazo(_linea, 2.5),
    );
    canvas.restore();
  }

  void _oveja(Canvas canvas) {
    const cara = Color(0xFFD9BE9C);
    for (final x in [258.0, 269.0, 286.0]) {
      _pata(canvas, x, 144, cara);
    }
    final copos = <(Offset, double)>[
      (const Offset(261, 134), 11),
      (const Offset(274, 128), 12),
      (const Offset(288, 132), 12),
      (const Offset(292, 144), 10),
      (const Offset(279, 147), 12),
      (const Offset(264, 145), 11),
    ];
    for (final (centro, radio) in copos) {
      canvas.drawCircle(centro, radio, _trazo(_linea, 2.4));
    }
    for (final (centro, radio) in copos) {
      canvas.drawCircle(centro, radio, _relleno(_lana));
    }
    canvas.drawCircle(const Offset(276, 138), 12, _relleno(_lana));
    final oreja = Path()..addOval(const Rect.fromLTWH(235, 124, 14, 7));
    _figura(canvas, oreja, cara);
    final cabeza = Path()..addOval(const Rect.fromLTWH(243, 121, 19, 25));
    _figura(canvas, cabeza, cara);
    canvas.drawCircle(const Offset(249, 131), 1.6, _relleno(_chip));
    canvas.drawCircle(const Offset(256, 131), 1.6, _relleno(_chip));
    canvas.drawCircle(const Offset(254, 121), 6, _relleno(_lana));
  }

  @override
  bool shouldRepaint(_Pintor anterior) => false;
}
