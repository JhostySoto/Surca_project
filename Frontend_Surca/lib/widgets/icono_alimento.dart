import 'package:flutter/material.dart';

import '../models/producto.dart';

/// Íconos de un solo color, dibujados para Surca.
enum Alimento {
  carrito,
  brocoli,
  papa,
  vaina,
  trigo,
  manzana,
  hojas,
  queso,
  huevos,
  carne,
  grano,
  miel,
  canasta,
}

/// El ícono que representa a cada categoría.
Alimento iconoCategoria(Categoria categoria) => switch (categoria) {
  Categoria.hortalizas => Alimento.brocoli,
  Categoria.tuberculos => Alimento.papa,
  Categoria.legumbres => Alimento.vaina,
  Categoria.cereales => Alimento.trigo,
  Categoria.frutas => Alimento.manzana,
  Categoria.hierbas => Alimento.hojas,
  Categoria.lacteos => Alimento.queso,
  Categoria.huevos => Alimento.huevos,
  Categoria.carnes => Alimento.carne,
  Categoria.cafe => Alimento.grano,
  Categoria.dulces => Alimento.miel,
  Categoria.otros => Alimento.canasta,
};

/// Es decorativo: el nombre de la categoría siempre va escrito al lado.
class IconoAlimento extends StatelessWidget {
  const IconoAlimento(
    this.alimento, {
    super.key,
    required this.color,
    this.tamano = 24,
  });

  final Alimento alimento;
  final Color color;
  final double tamano;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(tamano),
      painter: _PintorAlimento(alimento, color),
    ),
  );
}

class _PintorAlimento extends CustomPainter {
  const _PintorAlimento(this.alimento, this.color);

  final Alimento alimento;
  final Color color;

  Paint get _relleno => Paint()..color = color;

  Paint _linea(double grosor) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = grosor
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Recorta el dibujo para dejar detalles transparentes.
  Paint _corte([double grosor = 0]) => _linea(grosor)
    ..style = grosor > 0 ? PaintingStyle.stroke : PaintingStyle.fill
    ..blendMode = BlendMode.clear;

  @override
  void paint(Canvas canvas, Size size) {
    // Todos se dibujan sobre un cuadro de 48.
    canvas.scale(size.width / 48);
    canvas.saveLayer(const Rect.fromLTWH(0, 0, 48, 48), Paint());
    switch (alimento) {
      case Alimento.carrito:
        _carrito(canvas);
      case Alimento.brocoli:
        _brocoli(canvas);
      case Alimento.papa:
        _papa(canvas);
      case Alimento.trigo:
        _trigo(canvas);
      case Alimento.manzana:
        _manzana(canvas);
      case Alimento.queso:
        _queso(canvas);
      case Alimento.vaina:
        _vaina(canvas);
      case Alimento.hojas:
        _hojas(canvas);
      case Alimento.huevos:
        _huevos(canvas);
      case Alimento.carne:
        _carne(canvas);
      case Alimento.grano:
        _grano(canvas);
      case Alimento.miel:
        _miel(canvas);
      case Alimento.canasta:
        _canasta(canvas);
    }
    canvas.restore();
  }

  void _carrito(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(4, 8)
        ..lineTo(10, 8)
        ..lineTo(16, 32)
        ..lineTo(39, 32),
      _linea(4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(12, 13)
        ..lineTo(45, 13)
        ..lineTo(40, 27)
        ..lineTo(16, 27)
        ..close(),
      _relleno,
    );
    canvas.drawCircle(const Offset(19, 40), 4.2, _relleno);
    canvas.drawCircle(const Offset(36, 40), 4.2, _relleno);
  }

  void _brocoli(Canvas canvas) {
    // Tallo con dos ramas.
    canvas.drawPath(
      Path()
        ..moveTo(18, 26)
        ..lineTo(30, 26)
        ..lineTo(28, 43)
        ..quadraticBezierTo(24, 47, 20, 43)
        ..close(),
      _relleno,
    );
    for (final (centro, radio) in const [
      (Offset(12, 20), 9.0),
      (Offset(21, 12), 10.0),
      (Offset(32, 13), 9.5),
      (Offset(37, 22), 8.5),
      (Offset(24, 21), 9.0),
    ]) {
      canvas.drawCircle(centro, radio, _relleno);
    }
    canvas.drawPath(
      Path()
        ..moveTo(15, 27)
        ..quadraticBezierTo(22, 29, 24, 36)
        ..quadraticBezierTo(26, 29, 33, 27),
      _corte(2.2),
    );
  }

  void _papa(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(6, 30)
        ..cubicTo(3, 18, 15, 14, 22, 11)
        ..cubicTo(32, 4, 46, 9, 44, 21)
        ..cubicTo(43, 33, 32, 33, 25, 39)
        ..cubicTo(17, 45, 8, 40, 6, 30)
        ..close(),
      _relleno,
    );
    for (final (centro, radio) in const [
      (Offset(16, 27), 2.2),
      (Offset(28, 16), 2.0),
      (Offset(35, 24), 2.2),
      (Offset(21, 35), 1.6),
    ]) {
      canvas.drawCircle(centro, radio, _corte());
    }
  }

  /// Saco de granos con una espiga.
  void _trigo(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(12, 5)
        ..quadraticBezierTo(24, 9, 36, 5)
        ..lineTo(35, 12)
        ..quadraticBezierTo(44, 28, 38, 43)
        ..quadraticBezierTo(24, 47, 10, 43)
        ..quadraticBezierTo(4, 28, 13, 12)
        ..close(),
      _relleno,
    );
    canvas.drawLine(const Offset(14, 12.5), const Offset(34, 12.5), _corte(2));
    canvas.drawLine(const Offset(24, 39), const Offset(24, 19), _corte(2.2));
    for (final y in const [24.0, 30.0, 36.0]) {
      canvas.drawLine(Offset(24, y), Offset(17.5, y - 5), _corte(3.4));
      canvas.drawLine(Offset(24, y), Offset(30.5, y - 5), _corte(3.4));
    }
  }

  void _manzana(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(24, 15)
        ..cubicTo(30, 10, 43, 12, 43, 25)
        ..cubicTo(43, 36, 35, 45, 29, 44)
        ..quadraticBezierTo(24, 42, 19, 44)
        ..cubicTo(13, 45, 5, 36, 5, 25)
        ..cubicTo(5, 12, 18, 10, 24, 15)
        ..close(),
      _relleno,
    );
    canvas.drawLine(const Offset(24, 15), const Offset(22, 5), _linea(3));
    canvas.drawPath(
      Path()
        ..moveTo(26, 10)
        ..quadraticBezierTo(29, 2, 38, 3)
        ..quadraticBezierTo(35, 11, 26, 10)
        ..close(),
      _relleno,
    );
    canvas.drawPath(
      Path()
        ..moveTo(11, 25)
        ..quadraticBezierTo(11, 19, 17, 18),
      _corte(2.6),
    );
  }

  void _queso(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(4, 23)
        ..lineTo(33, 7)
        ..quadraticBezierTo(43, 12, 44, 23)
        ..lineTo(44, 41)
        ..lineTo(4, 41)
        ..close(),
      _relleno,
    );
    canvas.drawLine(const Offset(4, 23), const Offset(44, 23), _corte(2.4));
    canvas.drawCircle(const Offset(14, 31), 3.4, _corte());
    canvas.drawCircle(const Offset(29, 35), 2.6, _corte());
    canvas.drawCircle(const Offset(38, 29), 2.2, _corte());
  }

  /// Vaina abierta con sus granos.
  void _vaina(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(5, 40)
        ..cubicTo(8, 18, 24, 7, 43, 7)
        ..cubicTo(43, 27, 26, 43, 5, 40)
        ..close(),
      _relleno,
    );
    for (final centro in const [
      Offset(16, 33),
      Offset(24.5, 25.5),
      Offset(33, 17),
    ]) {
      canvas.drawCircle(centro, 4.2, _corte(2.2));
    }
  }

  /// Ramita con hojas.
  void _hojas(Canvas canvas) {
    canvas.drawLine(const Offset(24, 45), const Offset(24, 14), _linea(3));
    void hoja(double x, double y, double dx, double dy) => canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + dx * 0.1, y + dy, x + dx, y + dy)
        ..quadraticBezierTo(x + dx * 0.9, y, x, y)
        ..close(),
      _relleno,
    );
    hoja(24, 38, -18, -12);
    hoja(24, 33, 18, -12);
    hoja(24, 24, -15, -12);
    hoja(24, 20, 15, -12);
    canvas.drawOval(const Rect.fromLTRB(19, 3, 29, 17), _relleno);
  }

  void _huevos(Canvas canvas) {
    void huevo(Rect r) => canvas.drawPath(
      Path()
        ..moveTo(r.center.dx, r.top)
        ..cubicTo(
          r.right - 3,
          r.top,
          r.right,
          r.center.dy,
          r.right,
          r.center.dy + r.height * 0.1,
        )
        ..cubicTo(
          r.right,
          r.bottom,
          r.left,
          r.bottom,
          r.left,
          r.center.dy + r.height * 0.1,
        )
        ..cubicTo(r.left, r.center.dy, r.left + 3, r.top, r.center.dx, r.top)
        ..close(),
      _relleno,
    );
    huevo(const Rect.fromLTRB(5, 8, 29, 42));
    final delante = Path()..addOval(const Rect.fromLTRB(21, 17, 44, 45));
    canvas.drawPath(delante, _corte(4));
    huevo(const Rect.fromLTRB(22, 18, 43, 45));
  }

  /// Pierna de pollo.
  void _carne(Canvas canvas) {
    canvas.drawLine(const Offset(22, 26), const Offset(9, 39), _linea(7));
    canvas.drawCircle(const Offset(6.5, 36), 4.4, _relleno);
    canvas.drawCircle(const Offset(12, 41.5), 4.4, _relleno);
    canvas.drawOval(const Rect.fromLTRB(16, 4, 44, 31), _relleno);
    canvas.drawPath(
      Path()
        ..moveTo(26, 11)
        ..quadraticBezierTo(33, 8, 37, 14),
      _corte(2.6),
    );
  }

  /// Grano de café.
  void _grano(Canvas canvas) {
    canvas.drawOval(const Rect.fromLTRB(9, 4, 39, 44), _relleno);
    canvas.drawPath(
      Path()
        ..moveTo(27, 6)
        ..cubicTo(14, 17, 34, 31, 21, 42),
      _corte(3.4),
    );
  }

  /// Frasco de miel.
  void _miel(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromLTRBR(11, 4, 37, 12, const Radius.circular(3)),
      _relleno,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(7, 15, 41, 44, const Radius.circular(10)),
      _relleno,
    );
    canvas.drawPath(
      Path()
        ..moveTo(24, 21)
        ..quadraticBezierTo(33, 32, 28, 36)
        ..quadraticBezierTo(24, 40, 20, 36)
        ..quadraticBezierTo(15, 32, 24, 21)
        ..close(),
      _corte(),
    );
  }

  void _canasta(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(13, 21)
        ..cubicTo(14, 3, 34, 3, 35, 21),
      _linea(3.6),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(3, 18, 45, 25, const Radius.circular(3)),
      _relleno,
    );
    canvas.drawPath(
      Path()
        ..moveTo(7, 27)
        ..lineTo(41, 27)
        ..lineTo(36, 42)
        ..quadraticBezierTo(35, 44, 32, 44)
        ..lineTo(16, 44)
        ..quadraticBezierTo(13, 44, 12, 42)
        ..close(),
      _relleno,
    );
    for (final x in const [16.0, 24.0, 32.0]) {
      canvas.drawLine(Offset(x, 31), Offset(x, 39), _corte(2.6));
    }
  }

  @override
  bool shouldRepaint(_PintorAlimento anterior) =>
      anterior.alimento != alimento || anterior.color != color;
}
