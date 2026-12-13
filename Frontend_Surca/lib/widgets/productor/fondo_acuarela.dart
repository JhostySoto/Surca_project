import 'package:flutter/material.dart';

import '../catalogo/fondo_catalogo.dart';

/// Fondo de las cuatro secciones del productor y del comprador: lomas, surcos y
/// matas de pasto suaves, con un sol en el cielo y,
/// en modo oscuro, una luna. Al cambiar de modo el astro se va y llega el otro
/// con suavidad. Va una sola vez detrás de todas las secciones, así queda igual
/// y a la misma altura en cada una.
class FondoAcuarela extends StatelessWidget {
  const FondoAcuarela({
    super.key,
    this.astroArriba = 28,
    this.astroDerecha = 26,
    this.etapa,
  });

  static const alto = 170.0;

  /// Dónde va el sol o la luna, para que no choque con botones.
  final double astroArriba;
  final double astroDerecha;

  /// Si se da, el astro sigue un arco que sube por etapas: 0 abajo junto a la
  /// ubicación del catálogo y 1 arriba a la derecha (donde va siempre). Entre
  /// secciones viaja por la curva, no en línea recta. Reemplaza a
  /// [astroArriba] y [astroDerecha].
  final double? etapa;

  // Puntos del arco: inicio, control (lo que lo curva hacia arriba) y final,
  // como (arriba, derecha).
  static const _inicio = Offset(56, 130);
  static const _control = Offset(18, 118);
  static const _final = Offset(28, 26);

  /// Punto del arco para un avance entre 0 y 1 (curva de Bézier cuadrática).
  static Offset puntoDelArco(double t) {
    final u = 1 - t;
    return _inicio * (u * u) + _control * (2 * u * t) + _final * (t * t);
  }

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final astro = ExcludeSemantics(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 2000),
        switchInCurve: Curves.easeInOutCubic,
        switchOutCurve: Curves.easeInOutCubic,
        // El que se va gira mientras baja y se esconde poco a
        // poco detrás de la loma; el que llega sube girando.
        transitionBuilder: (hijo, animacion) => FadeTransition(
          opacity: CurvedAnimation(
            parent: animacion,
            curve: const Interval(0, 0.6),
          ),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.35, 1.6),
              end: Offset.zero,
            ).animate(animacion),
            child: RotationTransition(
              turns: Tween<double>(begin: -0.5, end: 0).animate(animacion),
              child: hijo,
            ),
          ),
        ),
        child: _Astro(key: ValueKey(oscuro), luna: oscuro),
      ),
    );
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: alto,
        width: double.infinity,
        child: Stack(
          children: [
            // El astro va recortado por la loma de atrás: sale de detrás de
            // ella al subir y se esconde al bajar.
            Positioned.fill(
              child: ClipPath(
                clipper: const _SobreLaLoma(),
                child: Stack(
                  children: [
                    if (etapa case final avance?)
                      // Al pasar a otra sección el astro viaja por el arco
                      // hasta su etapa.
                      // Se mueve con Transform (admite fracciones de píxel y no
                      // vuelve a acomodar nada), así el viaje se ve suave y no
                      // a saltitos de un píxel.
                      Positioned(
                        top: 0,
                        right: 0,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: avance),
                          duration: const Duration(milliseconds: 1400),
                          curve: Curves.easeInOutSine,
                          // Su propia capa: el brillo no se vuelve a pintar en
                          // cada cuadro.
                          child: RepaintBoundary(child: astro),
                          builder: (context, t, hijo) {
                            final punto = puntoDelArco(t);
                            return Transform.translate(
                              offset: Offset(-punto.dy, punto.dx),
                              child: hijo,
                            );
                          },
                        ),
                      )
                    else
                      // Al pasar a otra sección el astro se desliza a su nuevo
                      // lugar en vez de saltar.
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeInOutCubic,
                        top: astroArriba,
                        right: astroDerecha,
                        child: astro,
                      ),
                  ],
                ),
              ),
            ),
            const Positioned.fill(child: FondoCatalogo()),
          ],
        ),
      ),
    );
  }
}

/// Zona del cielo: todo lo que queda por encima de la loma verde del fondo.
/// Sigue la misma curva que dibuja [FondoCatalogo].
class _SobreLaLoma extends CustomClipper<Path> {
  const _SobreLaLoma();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(0, h * .66)
      ..cubicTo(w * .25, h * .52, w * .42, h * .74, w * .62, h * .56)
      ..cubicTo(w * .78, h * .42, w * .90, h * .50, w, h * .46)
      ..lineTo(w, 0)
      ..lineTo(0, 0)
      ..close();
  }

  @override
  bool shouldReclip(_SobreLaLoma anterior) => false;
}

class _Astro extends StatelessWidget {
  const _Astro({super.key, required this.luna});

  final bool luna;

  @override
  Widget build(BuildContext context) {
    final color = luna ? const Color(0xFFF5EFE3) : const Color(0xFFE8A55A);
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: luna ? 0.30 : 0.40),
            blurRadius: 22,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Icon(
        luna ? Icons.dark_mode_rounded : Icons.wb_sunny_rounded,
        size: 40,
        color: color,
      ),
    );
  }
}
