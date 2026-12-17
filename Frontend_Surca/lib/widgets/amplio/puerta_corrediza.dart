import 'package:flutter/material.dart';

import '../../tema/tema_app.dart';
import '../estilo_acceso.dart';
import 'campo_animado.dart';
import '../../l10n/textos.dart';

/// El ingreso en computadora: a la izquierda entrar, a la derecha crear cuenta
/// y, encima de uno de los dos, una puerta que se corre de lado a lado.
///
/// Dentro de la puerta va una ilustración del campo, más ancho que ella:
/// al correrse, la vista la recorre de punta a punta.
class PuertaCorrediza extends StatelessWidget {
  const PuertaCorrediza({
    super.key,
    required this.avance,
    required this.ingreso,
    required this.registro,
    required this.alCambiar,
  });

  /// 0 deja ver el ingreso y 1 deja ver el registro.
  final Animation<double> avance;
  final Widget ingreso;
  final Widget registro;

  /// Recibe `true` para ir a crear cuenta.
  final ValueChanged<bool> alCambiar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, espacio) {
        final mitad = espacio.maxWidth / 2;
        // Se arman una sola vez: al correr la puerta no se vuelven a dibujar.
        final izquierda = _Lado(child: ingreso);
        final derecha = _Lado(child: registro);
        return AnimatedBuilder(
          animation: avance,
          builder: (context, _) {
            final t = Curves.easeInOutCubic.transform(avance.value);
            return Stack(
              children: [
                // El lado que la puerta tapa del todo queda fuera: ni se ve ni
                // recibe el teclado, pero conserva lo escrito.
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: mitad,
                  child: Offstage(
                    offstage: avance.value == 1,
                    child: ExcludeFocus(
                      excluding: avance.value > .5,
                      child: izquierda,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: mitad,
                  child: Offstage(
                    offstage: avance.value == 0,
                    child: ExcludeFocus(
                      excluding: avance.value <= .5,
                      child: derecha,
                    ),
                  ),
                ),
                Positioned(
                  key: const Key('puerta'),
                  left: mitad * (1 - t),
                  top: 0,
                  bottom: 0,
                  width: mitad,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CampoAnimado(
                        key: const Key('imagen_puerta'),
                        vista: 1 - 2 * t,
                      ),
                      _Puerta(t: t, alCambiar: alCambiar),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Una mitad de la tarjeta, con su formulario al centro.
class _Lado extends StatelessWidget {
  const _Lado({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: EstiloAcceso(child: child),
        ),
      ),
    ),
  );
}

/// El título y el botón sobre la imagen, que invitan a pasar al otro lado. Van
/// sin fondo, para que el paisaje se vea entero.
class _Puerta extends StatelessWidget {
  const _Puerta({required this.t, required this.alCambiar});

  final double t;
  final ValueChanged<bool> alCambiar;

  static const _verde = Color(0xFF1F3D27);

  /// El borde verde oscuro de la pregunta, con su sombra debajo.
  static const _borde = [
    Shadow(color: Color(0x99000000), offset: Offset(0, 5), blurRadius: 5),
    Shadow(color: _verde, offset: Offset(2.6, 0.0)),
    Shadow(color: _verde, offset: Offset(2.4, 0.99)),
    Shadow(color: _verde, offset: Offset(1.84, 1.84)),
    Shadow(color: _verde, offset: Offset(0.99, 2.4)),
    Shadow(color: _verde, offset: Offset(0.0, 2.6)),
    Shadow(color: _verde, offset: Offset(-0.99, 2.4)),
    Shadow(color: _verde, offset: Offset(-1.84, 1.84)),
    Shadow(color: _verde, offset: Offset(-2.4, 0.99)),
    Shadow(color: _verde, offset: Offset(-2.6, 0.0)),
    Shadow(color: _verde, offset: Offset(-2.4, -0.99)),
    Shadow(color: _verde, offset: Offset(-1.84, -1.84)),
    Shadow(color: _verde, offset: Offset(-0.99, -2.4)),
    Shadow(color: _verde, offset: Offset(-0.0, -2.6)),
    Shadow(color: _verde, offset: Offset(0.99, -2.4)),
    Shadow(color: _verde, offset: Offset(1.84, -1.84)),
    Shadow(color: _verde, offset: Offset(2.4, -0.99)),
  ];

  /// Una sombra oscura y fina para que el texto blanco no se pierda en el trigo.
  static const _sombra = [
    Shadow(color: Color(0xCC10230F), offset: Offset(0, 1), blurRadius: 3),
  ];

  @override
  Widget build(BuildContext context) {
    // A medio camino cambia lo que dice; sale y entra desvaneciéndose.
    final enRegistro = t > .5;
    final quieta = (1 - 2 * t).abs().clamp(0.0, 1.0);
    return Opacity(
      opacity: quieta,
      child: Stack(
        children: [
          // El título y su explicación, encima de los agricultores.
          Align(
            alignment: const Alignment(0, -.17),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      enRegistro
                          ? context.textos.accesoYaTienesCuenta
                          : context.textos.accesoSinCuenta,
                      style: const TextStyle(
                        fontFamily: 'NotoSerif',
                        fontSize: 28,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        shadows: _borde,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Ancho corto para que las dos líneas queden parejas y no
                  // sobre una palabra sola.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Text(
                      enRegistro
                          ? context.textos.accesoEntraYSigue
                          : context.textos.accesoCreaLaTuya,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        shadows: _sombra,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // El botón, debajo de los agricultores, a la misma altura en los dos
          // lados.
          Align(
            alignment: const Alignment(0, .29),
            child: FilledButton(
              onPressed: () => alCambiar(!enRegistro),
              style: FilledButton.styleFrom(
                backgroundColor: _verde,
                foregroundColor: ColoresMarca.blanco,
                shape: const StadiumBorder(),
                minimumSize: const Size(200, 48),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    enRegistro
                        ? context.textos.accesoIniciarSesion
                        : context.textos.accesoCrearCuenta,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
