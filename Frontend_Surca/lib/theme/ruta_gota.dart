import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Cambio de pantalla en forma de gota: desde el punto tocado crece una onda
/// verde suave y detrás de ella la pantalla nueva. Al volver, se recoge hacia
/// el mismo punto.
class RutaGota<T> extends PageRoute<T> {
  RutaGota({required this.constructor, this.origen, super.settings});

  final WidgetBuilder constructor;

  /// Punto de la pantalla desde donde crece. Sin él, sale desde abajo.
  final Offset? origen;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 950);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 700);

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: constructor(context),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const onda = Interval(0, 0.68, curve: Curves.easeInOutCubic);
    const pantalla = Interval(0.18, 0.86, curve: Curves.easeInOutCubic);
    const contenido = Interval(0.52, 1, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        final aparece = contenido.transform(t);
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: _Circulo(origen, onda.transform(t)),
              child: const ColoredBox(color: SurcaColors.verdeSuave),
            ),
            ClipPath(
              clipper: _Circulo(origen, pantalla.transform(t)),
              child: ColoredBox(
                color: SurcaColors.crema,
                // Los campos aparecen subiendo un poco.
                child: Opacity(
                  opacity: aparece,
                  child: Transform.translate(
                    offset: Offset(0, 32 * (1 - aparece)),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Círculo que crece desde [origen] hasta cubrir toda la pantalla.
class _Circulo extends CustomClipper<Path> {
  const _Circulo(this.origen, this.avance);

  final Offset? origen;
  final double avance;

  @override
  Path getClip(Size size) {
    final centro = origen ?? Offset(size.width / 2, size.height);
    // La distancia a la esquina más lejana.
    final total = Offset(
      math.max(centro.dx, size.width - centro.dx),
      math.max(centro.dy, size.height - centro.dy),
    ).distance;
    return Path()
      ..addOval(Rect.fromCircle(center: centro, radius: total * avance));
  }

  @override
  bool shouldReclip(_Circulo anterior) =>
      anterior.avance != avance || anterior.origen != origen;
}
