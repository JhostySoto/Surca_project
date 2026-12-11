import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../l10n/traductor.dart';

/// Cesta de compras dibujada para Surca. Con [avance] de 0 a 1 la cesta salta
/// desde el piso, cae aplastándose, levanta el asa, recibe los alimentos uno
/// por uno y al final aparece un visto verde.
class CestaAlimentos extends StatelessWidget {
  const CestaAlimentos({
    super.key,
    this.avance = kAlwaysCompleteAnimation,
    this.ancho = 260,
  });

  /// Cuánto dura la animación completa.
  static const duracion = Duration(milliseconds: 2200);

  final Animation<double> avance;
  final double ancho;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Canasta con tu pedido'.tr,
      image: true,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(ancho),
          painter: _PintorCesta(avance),
        ),
      ),
    );
  }
}

// El dibujo se hace sobre un cuadro de 260 y luego se ajusta al tamaño pedido.
const _lado = 260.0;
const _piso = 232.0;
const _tinta = Color(0xFF1F3A28);

/// Alimento que cae dentro de la cesta: dónde queda, cómo se inclina y en qué
/// segundo empieza y termina de caer.
class _Alimento {
  const _Alimento(this.lugar, this.giro, this.inicio, this.fin, this.dibujar);

  final Offset lugar;
  final double giro;
  final double inicio;
  final double fin;
  final void Function(Canvas canvas) dibujar;
}

const _alimentos = <_Alimento>[
  _Alimento(Offset(162, 116), 0.16, 0.55, 0.85, _zanahoria),
  _Alimento(Offset(196, 130), 0.05, 0.74, 1.02, _tomate),
  _Alimento(Offset(76, 120), -0.18, 0.90, 1.20, _leche),
  _Alimento(Offset(108, 128), 0.12, 1.08, 1.36, _pan),
];

class _PintorCesta extends CustomPainter {
  _PintorCesta(this.avance) : super(repaint: avance);

  final Animation<double> avance;

  static double _tramo(double s, double inicio, double fin) =>
      ((s - inicio) / (fin - inicio)).clamp(0.0, 1.0);

  /// Valor que pasa suavemente por una lista de puntos (segundo, valor).
  static double _recorrido(double s, List<(double, double)> puntos) {
    if (s <= puntos.first.$1) return puntos.first.$2;
    for (var i = 1; i < puntos.length; i++) {
      final (segundo, valor) = puntos[i];
      if (s <= segundo) {
        final (antes, desde) = puntos[i - 1];
        final t = Curves.easeInOut.transform(_tramo(s, antes, segundo));
        return desde + (valor - desde) * t;
      }
    }
    return puntos.last.$2;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Los tiempos están en segundos.
    final s = avance.value * CestaAlimentos.duracion.inMilliseconds / 1000;
    canvas.scale(size.width / _lado);

    _fondo(canvas, s);

    // Altura: sale desde abajo, queda un instante en el aire y cae.
    final double altura;
    if (s < 0.24) {
      altura = 120 - 220 * Curves.easeOutCubic.transform(_tramo(s, 0, 0.24));
    } else {
      altura = -100 * (1 - Curves.easeInCubic.transform(_tramo(s, 0.30, 0.46)));
    }
    // Aplastada: mucho al caer y un poquito con cada alimento.
    var aplasta = _recorrido(s, const [
      (0, 0),
      (0.14, -0.10),
      (0.30, 0),
      (0.44, -0.08),
      (0.52, 0.38),
      (0.64, -0.10),
      (0.74, 0.04),
      (0.82, 0),
    ]);
    for (final a in _alimentos) {
      aplasta += 0.07 * math.sin(math.pi * _tramo(s, a.fin, a.fin + 0.16));
    }

    canvas.save();
    // Mientras sale, lo que está bajo la línea del piso no se ve.
    canvas.clipRect(const Rect.fromLTRB(-60, -200, 320, _piso));
    canvas.translate(130, _piso + altura);
    canvas.scale(1 + aplasta * 0.65, 1 - aplasta);
    canvas.translate(-130, -_piso);
    for (final a in _alimentos) {
      _caer(canvas, a, s);
    }
    _cesta(canvas);
    _asa(canvas, s);
    canvas.restore();

    _lineaPiso(canvas);
    _visto(canvas, s);
  }

  /// Mancha suave detrás de la cesta.
  void _fondo(Canvas canvas, double s) {
    final crece = Curves.easeOutBack.transform(_tramo(s, 0, 0.4));
    canvas.save();
    canvas.translate(130, 126);
    canvas.scale(crece);
    canvas.drawPath(
      Path()
        ..moveTo(-106, 6)
        ..cubicTo(-108, -50, -46, -62, -10, -74)
        ..cubicTo(40, -90, 112, -52, 108, 0)
        ..cubicTo(104, 56, 40, 70, -12, 66)
        ..cubicTo(-66, 62, -104, 48, -106, 6)
        ..close(),
      _color(0xFFEDE2CC),
    );
    canvas.restore();
  }

  void _caer(Canvas canvas, _Alimento alimento, double s) {
    final t = _tramo(s, alimento.inicio, alimento.fin);
    if (t == 0) return;
    final bajada = Curves.easeInQuad.transform(t);
    // Al llegar se hunde un poco y vuelve.
    final hundido =
        8 * math.sin(math.pi * _tramo(s, alimento.fin, alimento.fin + 0.18));
    final y = -70 + (alimento.lugar.dy + 70) * bajada + hundido;
    final vuelta = alimento.giro > 0 ? 0.9 : -0.9;
    canvas.save();
    canvas.translate(alimento.lugar.dx, y);
    canvas.rotate(alimento.giro + (1 - bajada) * vuelta);
    alimento.dibujar(canvas);
    canvas.restore();
  }

  void _cesta(Canvas canvas) {
    final cuerpo = Path()
      ..moveTo(48, 156)
      ..lineTo(212, 156)
      ..lineTo(195, 220)
      ..quadraticBezierTo(192, 231, 180, 231)
      ..lineTo(80, 231)
      ..quadraticBezierTo(68, 231, 65, 220)
      ..close();
    canvas.drawPath(cuerpo, _color(0xFF8DB580));
    // Tejido en rombos.
    canvas.save();
    canvas.clipPath(cuerpo);
    for (var x = -40.0; x <= 300; x += 26) {
      canvas.drawLine(Offset(x, 150), Offset(x + 90, 240), _borde(3.5));
      canvas.drawLine(Offset(x, 150), Offset(x - 90, 240), _borde(3.5));
    }
    canvas.restore();
    canvas.drawPath(cuerpo, _borde(5));
    final aro = RRect.fromRectAndRadius(
      const Rect.fromLTRB(34, 144, 226, 162),
      const Radius.circular(9),
    );
    canvas.drawRRect(aro, _color(0xFF5F9460));
    canvas.drawRRect(aro, _borde(5));
  }

  /// El asa está acostada sobre el borde y se levanta meciéndose.
  void _asa(Canvas canvas, double s) {
    final angulo = _recorrido(s, const [
      (0.50, -math.pi / 2),
      (0.70, 0.30),
      (0.88, -0.18),
      (1.04, 0.08),
      (1.18, 0),
    ]);
    final barra = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-8, -64, 8, 8),
      const Radius.circular(8),
    );
    canvas.save();
    canvas.translate(130, 153);
    canvas.rotate(angulo);
    canvas.drawRRect(barra, _color(0xFF5F9460));
    canvas.drawRRect(barra, _borde(4.5));
    canvas.drawCircle(Offset.zero, 3.5, _color(0xFFFFFFFF));
    canvas.restore();
  }

  void _lineaPiso(Canvas canvas) {
    final linea = _borde(5);
    canvas.drawLine(const Offset(24, _piso), const Offset(34, _piso), linea);
    canvas.drawLine(const Offset(50, _piso), const Offset(234, _piso), linea);
  }

  void _visto(Canvas canvas, double s) {
    const centro = Offset(216, 200);
    final circulo = Curves.easeOutBack.transform(_tramo(s, 1.46, 1.74));
    if (circulo <= 0) return;

    // Destellos que salen del círculo y se apagan.
    final destello = _tramo(s, 1.66, 2.15);
    if (destello > 0 && destello < 1) {
      final pintura = _borde(4)
        ..color = const Color(0xFF2E8B4F).withValues(alpha: 1 - destello);
      for (var i = 0; i < 8; i++) {
        final direccion = Offset.fromDirection(i * math.pi / 4);
        canvas.drawLine(
          centro + direccion * (32 + 12 * destello),
          centro + direccion * (38 + 18 * destello),
          pintura,
        );
      }
    }

    canvas.drawCircle(centro, 30 * circulo, Paint()..color = SurcaFijos.crema);
    canvas.drawCircle(centro, 25 * circulo, _color(0xFF2E8B4F));

    // El visto se dibuja de un extremo al otro.
    final trazado = Curves.easeInOut.transform(_tramo(s, 1.66, 1.98));
    if (trazado <= 0) return;
    final visto = Path()
      ..moveTo(centro.dx - 12, centro.dy + 1)
      ..lineTo(centro.dx - 4, centro.dy + 9)
      ..lineTo(centro.dx + 13, centro.dy - 8);
    for (final parte in visto.computeMetrics()) {
      canvas.drawPath(
        parte.extractPath(0, parte.length * trazado),
        _borde(6)..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorCesta anterior) => anterior.avance != avance;
}

Paint _color(int valor) => Paint()..color = Color(valor);

Paint _borde(double grosor) => Paint()
  ..color = _tinta
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Pinta una figura con relleno y contorno.
void _figura(Canvas canvas, Path figura, int relleno) {
  canvas.drawPath(figura, _color(relleno));
  canvas.drawPath(figura, _borde(4.5));
}

// Cada alimento se dibuja con su centro en (0, 0).

void _zanahoria(Canvas canvas) {
  const raiz = Offset(0, -34);
  for (final punta in const [
    Offset(-18, -66),
    Offset(0, -74),
    Offset(18, -64),
  ]) {
    canvas.drawLine(raiz, punta, _borde(13));
    canvas.drawLine(raiz, punta, _borde(5)..color = const Color(0xFF5AA043));
  }
  _figura(
    canvas,
    Path()
      ..moveTo(-20, -30)
      ..quadraticBezierTo(0, -44, 20, -30)
      ..quadraticBezierTo(18, 12, 0, 46)
      ..quadraticBezierTo(-18, 12, -20, -30)
      ..close(),
    0xFFE4792F,
  );
  canvas.drawLine(const Offset(-16, -12), const Offset(-4, -10), _borde(3));
  canvas.drawLine(const Offset(15, 4), const Offset(4, 6), _borde(3));
}

void _tomate(Canvas canvas) {
  _figura(
    canvas,
    Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 27)),
    0xFFD64B3F,
  );
  canvas.drawCircle(const Offset(-11, -9), 5, _color(0xFFF29A8F));
  _figura(
    canvas,
    Path()
      ..moveTo(0, -26)
      ..quadraticBezierTo(6, -44, 24, -40)
      ..quadraticBezierTo(16, -24, 0, -26)
      ..close(),
    0xFF5AA043,
  );
}

void _leche(Canvas canvas) {
  _figura(
    canvas,
    Path()
      ..moveTo(-26, -26)
      ..lineTo(-14, -46)
      ..lineTo(18, -46)
      ..lineTo(26, -26)
      ..lineTo(26, 44)
      ..lineTo(-26, 44)
      ..close(),
    0xFFFFFFFF,
  );
  _figura(
    canvas,
    Path()..addRect(const Rect.fromLTRB(-15, -56, 19, -46)),
    0xFF6BA6DE,
  );
  _figura(
    canvas,
    Path()..addRect(const Rect.fromLTRB(-26, -10, 26, 12)),
    0xFF6BA6DE,
  );
  canvas.drawLine(const Offset(-26, -26), const Offset(26, -26), _borde(4));
}

void _pan(Canvas canvas) {
  _figura(
    canvas,
    Path()
      ..addOval(Rect.fromCenter(center: Offset.zero, width: 38, height: 90)),
    0xFFE9B97A,
  );
  for (final y in const [-24.0, -6.0, 12.0]) {
    canvas.drawLine(
      Offset(-9, y + 3),
      Offset(8, y - 4),
      _borde(5)..color = const Color(0xFFFBE6C6),
    );
  }
}
