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

  // La pantalla nueva es pesada de construir. Si se armara mientras crece la
  // gota, ese cuadro tardaría tanto que el reloj de la animación saltaría y el
  // cambio se vería trabado. Por eso crece primero solo el círculo, que es
  // barato, y la pantalla se arma cuando el círculo ya cubrió todo. Su aparición
  // tiene su propio reloj, que arranca después de ese cuadro pesado, así no
  // se corta.
  //
  // Ojo: el navegador construye la ruta una vez "fuera de pantalla" con la
  // animación ya terminada (para medir los Hero). Ese cuadro no cuenta.
  bool _contenidoListo = false;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 480);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 360);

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
    const onda = Interval(0, 0.7, curve: Curves.easeInOutCubic);
    const pantalla = Interval(0.12, 0.88, curve: Curves.easeInOutCubic);
    // Al volver, el contenido se desvanece antes de que el círculo se recoja.
    const salida = Interval(0.35, 1, curve: Curves.easeOut);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        if (!offstage && t >= 0.85) _contenidoListo = true;
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: _Circulo(origen, onda.transform(t)),
              child: ColoredBox(color: SurcaFijos.verdeSuave),
            ),
            ClipPath(
              clipper: _Circulo(origen, pantalla.transform(t)),
              child: ColoredBox(
                color: SurcaFijos.crema,
                child: _contenidoListo
                    ? Opacity(
                        opacity: salida.transform(t),
                        child: _Aparece(child: child!),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Muestra la pantalla nueva con un fundido suave. Su reloj arranca después del
/// primer cuadro, que es el que arma todo y tarda más. Empieza apenas visible
/// (y no en cero) para que ese primer cuadro ya dibuje todo y el fundido no
/// tenga que prepararlo después.
class _Aparece extends StatefulWidget {
  const _Aparece({required this.child});

  final Widget child;

  @override
  State<_Aparece> createState() => _ApareceState();
}

class _ApareceState extends State<_Aparece>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reloj = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late final Animation<double> _opacidad = Tween<double>(
    begin: 0.02,
    end: 1,
  ).animate(CurvedAnimation(parent: _reloj, curve: Curves.easeOut));
  late final Animation<Offset> _sube = Tween<Offset>(
    begin: const Offset(0, 0.02),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _reloj, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _reloj.value = 1;
      } else {
        _reloj.forward();
      }
    });
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _opacidad,
    child: SlideTransition(position: _sube, child: widget.child),
  );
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
