import 'package:flutter/material.dart';

import '../../l10n/traductor.dart';

/// Mapa dibujado a mano (no es un mapa real): calles, un río, parques, la ruta
/// de la finca al destino y la distancia. Sirve de guía visual mientras no se
/// integra un mapa de verdad.
class MapaRuta extends StatelessWidget {
  const MapaRuta({
    super.key,
    required this.distancia,
    required this.minutos,
    this.alto = 190,
  });

  final String distancia;
  final int minutos;
  final double alto;

  // Puntos de la ruta en fracciones del ancho y alto.
  static const _ruta = [
    Offset(0.14, 0.32),
    Offset(0.22, 0.52),
    Offset(0.42, 0.68),
    Offset(0.66, 0.50),
    Offset(0.70, 0.66),
    Offset(0.86, 0.56),
  ];

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Mapa de la ruta, a {0}, unos {1} minutos'.trCon([
        distancia,
        minutos,
      ]),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: alto,
          child: LayoutBuilder(
            builder: (context, medidas) {
              final w = medidas.maxWidth;
              final h = medidas.maxHeight;
              Offset punto(Offset f) => Offset(f.dx * w, f.dy * h);
              final origen = punto(_ruta.first);
              final destino = punto(_ruta.last);
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _PintorMapa(
                        ruta: _ruta,
                        fondo: colores.surfaceContainerHighest,
                        calle: colores.surface,
                        parque: colores.primaryContainer,
                        rio: colores.tertiaryContainer,
                        linea: colores.primary,
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      'Loja',
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: colores.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  Positioned(
                    left: origen.dx - 18,
                    top: origen.dy - 40,
                    child: _Marcador(
                      icono: Icons.agriculture_rounded,
                      color: colores.primary,
                    ),
                  ),
                  Positioned(
                    left: destino.dx - 18,
                    top: destino.dy - 40,
                    child: _Marcador(
                      icono: Icons.location_on_rounded,
                      color: colores.primary,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colores.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(blurRadius: 6, color: Color(0x22000000)),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.directions_walk_rounded,
                            size: 16,
                            color: colores.onSurface,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'A {0} ({1} min)'.trCon([distancia, minutos]),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colores.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Gota con un ícono adentro, apuntando al lugar.
class _Marcador extends StatelessWidget {
  const _Marcador({required this.icono, required this.color});

  final IconData icono;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
          ),
          child: Icon(icono, size: 20, color: Colors.white),
        ),
        Container(width: 3, height: 6, color: color),
      ],
    );
  }
}

class _PintorMapa extends CustomPainter {
  _PintorMapa({
    required this.ruta,
    required this.fondo,
    required this.calle,
    required this.parque,
    required this.rio,
    required this.linea,
  });

  final List<Offset> ruta;
  final Color fondo;
  final Color calle;
  final Color parque;
  final Color rio;
  final Color linea;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = fondo);

    // Parques.
    final pintaParque = Paint()..color = parque.withValues(alpha: 0.8);
    for (final r in [
      Rect.fromLTWH(w * 0.02, h * 0.62, w * 0.14, h * 0.3),
      Rect.fromLTWH(w * 0.52, h * 0.08, w * 0.16, h * 0.18),
      Rect.fromLTWH(w * 0.84, h * 0.76, w * 0.14, h * 0.2),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(8)),
        pintaParque,
      );
    }

    // Calles en cuadrícula, algo inclinadas como en el centro de la ciudad.
    final pintaCalle = Paint()
      ..color = calle
      ..strokeWidth = 5;
    final pintaCallecita = Paint()
      ..color = calle.withValues(alpha: 0.8)
      ..strokeWidth = 2.5;
    for (var i = -2; i < 14; i++) {
      final x = i * w / 10;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + w * 0.08, h),
        i.isEven ? pintaCalle : pintaCallecita,
      );
    }
    for (var j = 0; j < 9; j++) {
      final y = j * h / 7;
      canvas.drawLine(
        Offset(0, y),
        Offset(w, y - h * 0.06),
        j.isEven ? pintaCalle : pintaCallecita,
      );
    }

    // Río que cruza la ciudad.
    final cauce = Path()
      ..moveTo(w * 0.32, 0)
      ..cubicTo(w * 0.28, h * 0.3, w * 0.4, h * 0.55, w * 0.34, h);
    canvas.drawPath(
      cauce,
      Paint()
        ..color = rio
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );

    // Ruta de la entrega.
    final camino = Path();
    for (var i = 0; i < ruta.length; i++) {
      final p = Offset(ruta[i].dx * w, ruta[i].dy * h);
      i == 0 ? camino.moveTo(p.dx, p.dy) : camino.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      camino,
      Paint()
        ..color = linea
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PintorMapa viejo) =>
      viejo.fondo != fondo || viejo.linea != linea || viejo.calle != calle;
}
