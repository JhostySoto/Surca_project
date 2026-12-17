import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Bandera pequeña dibujada a mano para el botón de idioma: Estados Unidos
/// para inglés y Ecuador para español. No usa imágenes ni emojis, así se ve
/// igual en cualquier teléfono.
class BanderaIdioma extends StatelessWidget {
  const BanderaIdioma({
    super.key,
    required this.ingles,
    this.ancho = 24,
    this.redonda = false,
  });

  /// `true` dibuja la de Estados Unidos; `false`, la de Ecuador.
  final bool ingles;
  final double ancho;

  /// Recortada en círculo (para el botón redondo del catálogo).
  final bool redonda;

  @override
  Widget build(BuildContext context) {
    final alto = redonda ? ancho : ancho * 2 / 3;
    final pintura = CustomPaint(
      size: Size(ancho, alto),
      painter: _PintorBandera(ingles: ingles),
    );
    final borde = Border.all(color: Colors.black.withValues(alpha: 0.15));
    return Semantics(
      label: ingles ? 'Bandera de Estados Unidos' : 'Bandera de Ecuador',
      child: Container(
        width: ancho,
        height: alto,
        foregroundDecoration: BoxDecoration(
          shape: redonda ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: redonda ? null : BorderRadius.circular(3),
          border: borde,
        ),
        child: redonda
            ? ClipOval(child: pintura)
            : ClipRRect(borderRadius: BorderRadius.circular(3), child: pintura),
      ),
    );
  }
}

class _PintorBandera extends CustomPainter {
  _PintorBandera({required this.ingles});

  final bool ingles;

  // Colores oficiales aproximados de cada bandera.
  static const _rojoEeuu = Color(0xFFB22234);
  static const _azulEeuu = Color(0xFF3C3B6E);
  static const _amarilloEc = Color(0xFFFFDD00);
  static const _azulEc = Color(0xFF034EA2);
  static const _rojoEc = Color(0xFFED1C24);

  @override
  void paint(Canvas canvas, Size size) {
    if (ingles) {
      _estadosUnidos(canvas, size);
    } else {
      _ecuador(canvas, size);
    }
  }

  void _estadosUnidos(Canvas canvas, Size size) {
    final pincel = Paint();
    // 13 franjas, empezando y terminando en rojo.
    final franja = size.height / 13;
    for (var i = 0; i < 13; i++) {
      pincel.color = i.isEven ? _rojoEeuu : Colors.white;
      canvas.drawRect(
        Rect.fromLTWH(0, i * franja, size.width, franja + 0.5),
        pincel,
      );
    }
    // Cantón azul con estrellas como puntos (a este tamaño no se distinguen
    // las puntas).
    final canton = Rect.fromLTWH(0, 0, size.width * 0.45, franja * 7);
    canvas.drawRect(canton, pincel..color = _azulEeuu);
    pincel.color = Colors.white;
    const filas = 3;
    const columnas = 4;
    final radio = math.max(0.5, canton.height / 18);
    for (var f = 0; f < filas; f++) {
      for (var c = 0; c < columnas; c++) {
        canvas.drawCircle(
          Offset(
            canton.left + canton.width * (c + 0.5) / columnas,
            canton.top + canton.height * (f + 0.5) / filas,
          ),
          radio,
          pincel,
        );
      }
    }
  }

  void _ecuador(Canvas canvas, Size size) {
    final pincel = Paint();
    // Amarillo la mitad de arriba; azul y rojo un cuarto cada uno.
    final mitad = size.height / 2;
    final cuarto = size.height / 4;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, mitad + 0.5),
      pincel..color = _amarilloEc,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, mitad, size.width, cuarto + 0.5),
      pincel..color = _azulEc,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, mitad + cuarto, size.width, cuarto),
      pincel..color = _rojoEc,
    );
    // Escudo simplificado al centro: lo que la distingue de la de Colombia.
    final centro = Offset(size.width / 2, size.height / 2);
    final escudo = Rect.fromCenter(
      center: centro,
      width: size.height * 0.28,
      height: size.height * 0.36,
    );
    canvas.drawOval(escudo, pincel..color = const Color(0xFF5B8DBE));
    canvas.drawOval(
      escudo,
      pincel
        ..color = const Color(0xFF6B4A2B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.6, size.height * 0.04),
    );
  }

  @override
  bool shouldRepaint(_PintorBandera viejo) => viejo.ingles != ingles;
}
