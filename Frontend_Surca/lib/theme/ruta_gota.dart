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
  Duration get transitionDuration => const Duration(milliseconds: 520);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 360);

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  // La pantalla nueva es pesada y su primer cuadro tarda. Si el reloj corriera
  // durante ese cuadro, la gota saltaría o se vería un fondo vacío. Por eso el
  // reloj se detiene al abrir y arranca cuando la pantalla ya está armada:
  // mientras tanto se sigue viendo la pantalla anterior.
  @override
  TickerFuture didPush() {
    final avance = super.didPush();
    controller!.stop();
    var cerrada = false;
    completed.whenComplete(() => cerrada = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!cerrada && isActive) controller!.forward();
    });
    return avance;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    // En su propia capa: la gota solo cambia el recorte, sin volver a dibujarla.
    child: RepaintBoundary(child: constructor(context)),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const onda = Interval(0, 0.82, curve: Curves.easeInOutCubic);
    const pantalla = Interval(0.08, 1, curve: Curves.easeInOutCubic);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: _Circulo(origen, onda.transform(t)),
              child: const ColoredBox(color: SurcaFijos.verdeSuave),
            ),
            // La pantalla nueva se descubre dentro de la gota desde el inicio:
            // nunca hay un círculo vacío esperando.
            ClipPath(
              clipper: _Circulo(origen, pantalla.transform(t)),
              child: ColoredBox(color: SurcaFijos.crema, child: child),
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
