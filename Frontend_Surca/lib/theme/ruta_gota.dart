import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Cambio de pantalla en forma de gota: desde el centro crece una onda verde
/// suave y detrás de ella la pantalla nueva. Al volver, se recoge hacia el
/// centro.
class RutaGota<T> extends PageRoute<T> {
  RutaGota({required this.constructor, super.settings});

  final WidgetBuilder constructor;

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
              clipper: _Circulo(onda.transform(t)),
              child: const ColoredBox(color: SurcaFijos.verdeSuave),
            ),
            // La pantalla nueva se descubre dentro de la gota desde el inicio:
            // nunca hay un círculo vacío esperando.
            ClipPath(
              clipper: _Circulo(pantalla.transform(t)),
              child: ColoredBox(color: SurcaFijos.crema, child: child),
            ),
          ],
        );
      },
    );
  }
}

/// Círculo que crece desde el centro hasta cubrir toda la pantalla.
class _Circulo extends CustomClipper<Path> {
  const _Circulo(this.avance);

  final double avance;

  @override
  Path getClip(Size size) {
    final centro = size.center(Offset.zero);
    // La distancia del centro a las esquinas.
    final total = centro.distance;
    return Path()
      ..addOval(Rect.fromCircle(center: centro, radius: total * avance));
  }

  @override
  bool shouldReclip(_Circulo anterior) => anterior.avance != avance;
}
