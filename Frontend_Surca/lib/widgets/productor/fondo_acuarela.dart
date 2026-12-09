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
  });

  static const alto = 170.0;

  /// Dónde va el sol o la luna, para que no choque con botones.
  final double astroArriba;
  final double astroDerecha;

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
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
                    Positioned(
                      top: astroArriba,
                      right: astroDerecha,
                      child: ExcludeSemantics(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 2000),
                          switchInCurve: Curves.easeInOutCubic,
                          switchOutCurve: Curves.easeInOutCubic,
                          transitionBuilder: (hijo, animacion) =>
                              FadeTransition(
                                opacity: CurvedAnimation(
                                  parent: animacion,
                                  curve: const Interval(0, 0.5),
                                ),
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 1.6),
                                    end: Offset.zero,
                                  ).animate(animacion),
                                  child: hijo,
                                ),
                              ),
                          child: _Astro(key: ValueKey(oscuro), luna: oscuro),
                        ),
                      ),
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
