import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import '../l10n/textos.dart';

// Adornos de la bienvenida y del ingreso, dibujados para Surca. Son decorativos.

/// Una rama: un tallo curvo con hojas alternadas que se achican hacia la punta.
void dibujarRama(
  Canvas canvas, {
  required Offset desde,
  required Offset control,
  required Offset hasta,
  required double hoja,
  required Color color,
  int hojas = 7,
  double grosor = 1.6,
}) {
  final tallo = Path()
    ..moveTo(desde.dx, desde.dy)
    ..quadraticBezierTo(control.dx, control.dy, hasta.dx, hasta.dy);
  canvas.drawPath(
    tallo,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round,
  );
  final medida = tallo.computeMetrics().first;
  for (var i = 0; i <= hojas; i++) {
    final avance = (i + 0.7) / (hojas + 0.7);
    final punto = medida.getTangentForOffset(medida.length * avance)!;
    // La última hoja sigue la dirección del tallo.
    final giro = i == hojas ? 0.0 : (i.isEven ? 0.75 : -0.75);
    _hoja(
      canvas,
      punto.position,
      math.atan2(punto.vector.dy, punto.vector.dx) + giro,
      hoja * (1 - avance * 0.35),
      color,
    );
  }
}

/// Hoja de largo 1. Se crea una sola vez y se reutiliza girada y agrandada.
final Path _formaHoja = Path()
  ..quadraticBezierTo(0.5, -0.34, 1, 0)
  ..quadraticBezierTo(0.5, 0.34, 0, 0)
  ..close();

void _hoja(
  Canvas canvas,
  Offset base,
  double angulo,
  double largo,
  Color color,
) {
  canvas
    ..save()
    ..translate(base.dx, base.dy)
    ..rotate(angulo)
    ..scale(largo)
    ..drawPath(_formaHoja, Paint()..color = color)
    ..restore();
}

/// Etiqueta de papel que cuelga desde arriba.
class EtiquetaLocal extends StatelessWidget {
  const EtiquetaLocal({super.key, this.compacta = false});

  /// Más baja, para cuando el teléfono está acostado.
  final bool compacta;

  @override
  Widget build(BuildContext context) {
    const fuerte = TextStyle(
      fontSize: 18,
      height: 1.15,
      fontWeight: FontWeight.w800,
      color: ColoresMarca.verdeOscuro,
    );
    Widget conHojas(String texto) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const HojaSuelta(angulo: math.pi * 1.2),
        const SizedBox(width: 5),
        Text(texto, style: fuerte),
        const SizedBox(width: 5),
        const HojaSuelta(angulo: -math.pi * 0.2),
      ],
    );
    final arriba = MediaQuery.paddingOf(context).top;
    // Es un adorno: la letra grande solo lo agranda un poco.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: CustomPaint(
        painter: const _PintorPapel(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, arriba + 8, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (compacta)
                // Se achica si no cabe en una sola línea.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: conHojas(context.textos.accesoSelloCompleto),
                )
              else ...[
                conHojas('100%'),
                Text(context.textos.accesoSelloProducto, style: fuerte),
                conHojas(context.textos.accesoSelloLocal),
              ],
              const SizedBox(height: 4),
              Text(
                context.textos.accesoSelloLugar,
                style: const TextStyle(
                  fontSize: 12,
                  color: ColoresMarca.verdeOscuro,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PintorPapel extends CustomPainter {
  const _PintorPapel();

  @override
  void paint(Canvas canvas, Size size) {
    // El borde de abajo va rasgado, con dientes irregulares.
    const dientes = [0.0, 3.0, 1.0, 4.0, 1.5, 3.5, 0.5, 2.5];
    const pasos = 22;
    final papel = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0);
    for (var i = 0; i <= pasos; i++) {
      papel.lineTo(
        size.width * (1 - i / pasos),
        size.height - dientes[i % dientes.length],
      );
    }
    papel.close();
    canvas
      ..drawShadow(papel, ColoresMarca.negro, 4, false)
      ..drawPath(papel, Paint()..color = ColoresMarca.crema);
  }

  @override
  bool shouldRepaint(_PintorPapel anterior) => false;
}

class HojaSuelta extends StatelessWidget {
  const HojaSuelta({
    super.key,
    required this.angulo,
    this.tamano = 14,
    this.color = ColoresMarca.verdeOscuro,
  });

  final double angulo;
  final double tamano;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(tamano),
    painter: _PintorHojas([
      (Offset(tamano / 2, tamano / 2), angulo, tamano + 1),
    ], color: color),
  );
}

/// Tres brotes a cada lado del nombre. [haciaIzquierda] los orienta.
class Brotes extends StatelessWidget {
  const Brotes({super.key, required this.haciaIzquierda});

  final bool haciaIzquierda;

  @override
  Widget build(BuildContext context) {
    final base = haciaIzquierda ? math.pi : 0.0;
    final x = haciaIzquierda ? 24.0 : 2.0;
    return CustomPaint(
      size: const Size(26, 40),
      painter: _PintorHojas([
        (Offset(x, 14), base - (haciaIzquierda ? -0.65 : 0.65), 19.0),
        (Offset(x, 21), base, 22.0),
        (Offset(x, 28), base + (haciaIzquierda ? -0.65 : 0.65), 17.0),
      ], color: ColoresMarca.crema),
    );
  }
}

class _PintorHojas extends CustomPainter {
  const _PintorHojas(this.hojas, {this.color = ColoresMarca.verdeOscuro});

  /// Cada hoja: desde dónde nace, hacia dónde apunta y cuánto mide.
  final List<(Offset, double, double)> hojas;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (centro, angulo, largo) in hojas) {
      // La primera medida se centra cuando la hoja va sola.
      final base = hojas.length == 1
          ? centro - Offset(math.cos(angulo), math.sin(angulo)) * (largo / 2)
          : centro;
      _hoja(canvas, base, angulo, largo, color);
    }
  }

  @override
  bool shouldRepaint(_PintorHojas anterior) => false;
}

/// Línea de hojas que separa el nombre de la frase.
class SeparadorHojas extends StatelessWidget {
  const SeparadorHojas({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: CustomPaint(size: Size(220, 24), painter: _PintorSeparador()),
  );
}

class _PintorSeparador extends CustomPainter {
  const _PintorSeparador();

  @override
  void paint(Canvas canvas, Size size) {
    const color = ColoresMarca.verdeSuave;
    final centro = size.center(Offset.zero);
    final punto = Paint()..color = color;
    canvas.drawCircle(centro, 2.6, punto);
    for (final lado in const [-1.0, 1.0]) {
      dibujarRama(
        canvas,
        desde: centro + Offset(lado * 9, 0),
        control: centro + Offset(lado * 45, 7),
        hasta: centro + Offset(lado * 82, -1),
        hoja: 12,
        hojas: 6,
        grosor: 1,
        color: color,
      );
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(
          centro + Offset(lado * (91 + i * 7), 0),
          1.4 - i * 0.3,
          punto,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PintorSeparador anterior) => false;
}

/// Ramas pequeñas que asoman arriba y abajo del botón.
class MarcoDeRamas extends StatelessWidget {
  const MarcoDeRamas({super.key, required this.child, this.abajo = true});

  final Widget child;

  /// Sin las ramas de abajo no se deja espacio debajo del botón, así puede ir
  /// otro botón cerca.
  final bool abajo;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PintorMarco(abajo: abajo),
    child: Padding(
      padding: EdgeInsets.only(top: 26, bottom: abajo ? 26 : 0),
      child: child,
    ),
  );
}

class _PintorMarco extends CustomPainter {
  const _PintorMarco({required this.abajo});

  final bool abajo;

  @override
  void paint(Canvas canvas, Size size) {
    final color = ColoresMarca.verdeSuave.withValues(alpha: 0.65);
    final medio = size.width / 2;
    for (final lado in const [-1.0, 1.0]) {
      // Arriba nacen del botón y suben; abajo, al revés.
      for (final (y, sentido) in [
        (28.0, -1.0),
        if (abajo) (size.height - 28, 1.0),
      ]) {
        dibujarRama(
          canvas,
          desde: Offset(medio + lado * 62, y),
          control: Offset(medio + lado * 42, y + sentido * 22),
          hasta: Offset(medio + lado * 8, y + sentido * 21),
          hoja: 13,
          hojas: 5,
          grosor: 1,
          color: color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PintorMarco anterior) => anterior.abajo != abajo;
}
