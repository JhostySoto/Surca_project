import 'package:flutter/material.dart';

import '../../models/producto.dart';

/// Dorado de los detalles en las tarjetas de categorías.
const doradoCategorias = Color(0xFFC39A3B);

/// Ícono de línea de una categoría, con detalles dorados. Dibujo propio y
/// decorativo: el nombre siempre va escrito debajo.
class IconoCategoriaLinea extends StatelessWidget {
  const IconoCategoriaLinea(
    this.categoria, {
    super.key,
    required this.color,
    this.tamano = 46,
  });

  final Categoria categoria;
  final Color color;
  final double tamano;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(tamano),
      painter: _Pintor(categoria, color),
    ),
  );
}

class _Pintor extends CustomPainter {
  const _Pintor(this.categoria, this.color);

  final Categoria categoria;
  final Color color;

  Paint _linea(Color c, [double grosor = 2]) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = grosor
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint get _verde => _linea(color);
  Paint get _oro => _linea(doradoCategorias, 1.6);

  @override
  void paint(Canvas canvas, Size size) {
    // Todos se dibujan sobre un cuadro de 48.
    canvas.scale(size.width / 48);
    switch (categoria) {
      case Categoria.hortalizas:
        _brocoli(canvas);
      case Categoria.tuberculos:
        _papa(canvas);
      case Categoria.legumbres:
        _vaina(canvas);
      case Categoria.cereales:
        _trigo(canvas);
      case Categoria.frutas:
        _manzana(canvas);
      case Categoria.hierbas:
        _hierbas(canvas);
      case Categoria.lacteos:
        _queso(canvas);
      case Categoria.huevos:
        _huevos(canvas);
      case Categoria.carnes:
        _pollo(canvas);
      case Categoria.cafe:
        _cafe(canvas);
      case Categoria.dulces:
        _miel(canvas);
      case Categoria.otros:
        break;
    }
  }

  void _brocoli(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(17, 29)
        ..cubicTo(9, 33, 2, 24, 8, 19)
        ..cubicTo(6, 11, 15, 7, 19, 11)
        ..cubicTo(21, 3, 33, 4, 34, 11)
        ..cubicTo(42, 9, 46, 18, 40, 22)
        ..cubicTo(45, 29, 36, 34, 31, 29)
        ..cubicTo(28, 33, 20, 33, 17, 29),
      _verde,
    );
    canvas.drawPath(
      Path()
        ..moveTo(19, 31)
        ..lineTo(21, 44)
        ..lineTo(28, 44)
        ..lineTo(29, 31),
      _verde,
    );
    canvas.drawPath(
      Path()
        ..moveTo(15, 20)
        ..quadraticBezierTo(18, 16, 22, 18)
        ..moveTo(27, 15)
        ..quadraticBezierTo(31, 14, 33, 18),
      _oro,
    );
  }

  void _papa(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(7, 31)
        ..cubicTo(4, 20, 15, 17, 22, 12)
        ..cubicTo(31, 5, 45, 9, 43, 20)
        ..cubicTo(42, 31, 32, 32, 25, 38)
        ..cubicTo(17, 44, 9, 40, 7, 31)
        ..close(),
      _verde,
    );
    for (final p in const [
      Offset(16, 28),
      Offset(27, 18),
      Offset(34, 24),
      Offset(21, 35),
    ]) {
      canvas.drawCircle(p, 1.2, _oro);
    }
  }

  void _vaina(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(8, 40)
        ..cubicTo(8, 19, 24, 7, 42, 6)
        ..cubicTo(42, 27, 27, 43, 8, 40)
        ..close(),
      _verde,
    );
    canvas.drawPath(
      Path()
        ..moveTo(8, 40)
        ..cubicTo(16, 39, 36, 22, 42, 6)
        ..moveTo(8, 40)
        ..lineTo(4, 44),
      _verde,
    );
    for (final p in const [Offset(17, 27), Offset(24, 20), Offset(32, 14)]) {
      canvas.drawCircle(p, 3, _oro);
    }
  }

  void _grano(Canvas canvas, Offset base, double giro, Paint pintura) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(giro);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-4.5, -4.5, 0, -10)
        ..quadraticBezierTo(4.5, -4.5, 0, 0),
      pintura,
    );
    canvas.restore();
  }

  void _trigo(Canvas canvas) {
    canvas.drawLine(const Offset(24, 46), const Offset(24, 14), _verde);
    _grano(canvas, const Offset(24, 14), 0, _verde);
    for (final y in const [21.0, 28.0, 35.0]) {
      _grano(canvas, Offset(24, y), -0.75, _verde);
      _grano(canvas, Offset(24, y), 0.75, _verde);
    }
    canvas.drawPath(
      Path()
        ..moveTo(15, 16)
        ..lineTo(13, 6)
        ..moveTo(33, 16)
        ..lineTo(35, 6),
      _oro,
    );
  }

  void _manzana(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(24, 16)
        ..cubicTo(30, 11, 42, 13, 42, 26)
        ..cubicTo(42, 36, 35, 45, 29, 43)
        ..quadraticBezierTo(24, 41, 19, 43)
        ..cubicTo(13, 45, 6, 36, 6, 26)
        ..cubicTo(6, 13, 18, 11, 24, 16)
        ..quadraticBezierTo(23, 9, 26, 5),
      _verde,
    );
    canvas.drawPath(
      Path()
        ..moveTo(26, 10)
        ..quadraticBezierTo(29, 2, 38, 4)
        ..quadraticBezierTo(34, 12, 26, 10),
      _verde,
    );
    canvas.drawPath(
      Path()
        ..moveTo(11, 26)
        ..quadraticBezierTo(11, 20, 17, 19),
      _oro,
    );
  }

  void _hoja(Canvas canvas, Offset base, double giro, Paint pintura) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(giro);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-6, -7, 0, -14)
        ..quadraticBezierTo(6, -7, 0, 0)
        ..lineTo(0, -8),
      pintura,
    );
    canvas.restore();
  }

  void _hierbas(Canvas canvas) {
    canvas.drawLine(const Offset(24, 46), const Offset(24, 18), _verde);
    _hoja(canvas, const Offset(24, 18), 0, _verde);
    _hoja(canvas, const Offset(24, 26), -0.95, _verde);
    _hoja(canvas, const Offset(24, 26), 0.95, _verde);
    _hoja(canvas, const Offset(24, 38), -1.15, _verde);
    _hoja(canvas, const Offset(24, 38), 1.15, _oro);
  }

  void _queso(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(5, 23)
        ..lineTo(32, 9)
        ..quadraticBezierTo(43, 13, 44, 23)
        ..close()
        ..moveTo(5, 23)
        ..lineTo(5, 41)
        ..lineTo(44, 37)
        ..lineTo(44, 23),
      _verde,
    );
    canvas.drawCircle(const Offset(14, 31), 3.2, _oro);
    canvas.drawCircle(const Offset(29, 33), 2.6, _oro);
    canvas.drawCircle(const Offset(37, 29), 1.6, _oro);
    canvas.drawCircle(const Offset(28, 17), 2, _oro);
  }

  Path _huevo(Rect r) => Path()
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
    ..close();

  void _huevos(Canvas canvas) {
    final delante = _huevo(const Rect.fromLTRB(22, 17, 44, 45));
    // El de atrás no se dibuja por donde lo tapa el de delante.
    canvas.save();
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(const Rect.fromLTWH(0, 0, 48, 48)),
        delante,
      ),
    );
    canvas.drawPath(_huevo(const Rect.fromLTRB(5, 5, 30, 40)), _verde);
    canvas.restore();
    canvas.drawPath(delante, _verde);
    canvas.drawPath(
      Path()
        ..moveTo(10, 23)
        ..quadraticBezierTo(11, 14, 16, 10)
        ..moveTo(26, 33)
        ..quadraticBezierTo(27, 25, 31, 22),
      _oro,
    );
  }

  /// Pollo entero en bandeja.
  void _pollo(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(33, 34)
        ..cubicTo(27, 42, 9, 41, 6, 32)
        ..cubicTo(3, 22, 14, 15, 24, 18)
        ..cubicTo(30, 20, 32, 22, 37, 17),
      _verde,
    );
    canvas.drawPath(
      Path()
        ..moveTo(37, 17)
        ..cubicTo(35, 10, 44, 8, 43, 14)
        ..cubicTo(49, 14, 46, 23, 40, 20)
        ..lineTo(33, 34),
      _verde,
    );
    canvas.drawPath(
      Path()
        ..moveTo(14, 33)
        ..cubicTo(16, 25, 27, 23, 31, 29),
      _oro,
    );
    canvas.drawLine(const Offset(7, 43), const Offset(36, 43), _verde);
  }

  void _cafe(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(7, 43)
        ..quadraticBezierTo(22, 30, 40, 7),
      _verde,
    );
    _hoja(canvas, const Offset(17, 34), -0.9, _verde);
    _hoja(canvas, const Offset(30, 20), -0.7, _verde);
    _hoja(canvas, const Offset(20, 31), 1.9, _verde);
    _hoja(canvas, const Offset(34, 15), 1.6, _verde);
    canvas.drawCircle(const Offset(24, 22), 3.2, _oro);
    canvas.drawCircle(const Offset(27.5, 16), 3.2, _oro);
  }

  /// Frasco de miel con celdas.
  void _miel(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromLTRBR(13, 4, 35, 11, const Radius.circular(2.5)),
      _verde,
    );
    canvas.drawPath(
      Path()
        ..moveTo(15, 11)
        ..quadraticBezierTo(8, 15, 8, 21)
        ..lineTo(8, 38)
        ..quadraticBezierTo(8, 45, 15, 45)
        ..lineTo(33, 45)
        ..quadraticBezierTo(40, 45, 40, 38)
        ..lineTo(40, 21)
        ..quadraticBezierTo(40, 15, 33, 11),
      _verde,
    );
    canvas.drawLine(const Offset(8, 22), const Offset(40, 22), _verde);
    for (final p in const [
      Offset(20.5, 30),
      Offset(27.5, 30),
      Offset(24, 36),
    ]) {
      canvas.drawCircle(p, 3.6, _oro);
    }
  }

  @override
  bool shouldRepaint(_Pintor anterior) =>
      anterior.categoria != categoria || anterior.color != color;
}
