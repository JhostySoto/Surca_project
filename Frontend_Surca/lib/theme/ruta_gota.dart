import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Cambio de pantalla en forma de gota: desde el centro crece una onda verde
/// suave y detrás de ella la pantalla nueva. Al volver, se recoge hacia el
/// centro.
class RutaGota<T> extends PageRoute<T> {
  RutaGota({required this.constructor, super.settings});

  final WidgetBuilder constructor;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 420);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 300);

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
      child: ColoredBox(color: SurcaFijos.crema, child: child),
      builder: (context, child) {
        final t = animation.value;
        // La onda se pinta como un círculo y solo la pantalla se recorta: con
        // un recorte en vez de dos, pesa la mitad en teléfonos modestos.
        return CustomPaint(
          painter: t < 1 ? _Onda(onda.transform(t)) : null,
          child: ClipOval(
            clipper: _Circulo(pantalla.transform(t)),
            clipBehavior: t < 1 ? Clip.hardEdge : Clip.none,
            child: child,
          ),
        );
      },
    );
  }
}

/// Radio que cubre hasta las esquinas cuando [avance] llega a 1.
Rect _circulo(Size size, double avance) => Rect.fromCircle(
  center: size.center(Offset.zero),
  radius: size.center(Offset.zero).distance * avance,
);

/// La onda verde que va por delante de la pantalla.
class _Onda extends CustomPainter {
  const _Onda(this.avance);

  final double avance;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawOval(
    _circulo(size, avance),
    Paint()..color = SurcaFijos.verdeSuave,
  );

  @override
  bool shouldRepaint(_Onda anterior) => anterior.avance != avance;
}

/// Círculo que crece desde el centro hasta cubrir toda la pantalla.
class _Circulo extends CustomClipper<Rect> {
  const _Circulo(this.avance);

  final double avance;

  @override
  Rect getClip(Size size) => _circulo(size, avance);

  @override
  bool shouldReclip(_Circulo anterior) => anterior.avance != avance;
}
