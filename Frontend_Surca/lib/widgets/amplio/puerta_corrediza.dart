import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../estilo_acceso.dart';
import 'paisaje_acceso.dart';

/// El ingreso en computadora: a la izquierda entrar, a la derecha crear cuenta
/// y, encima de uno de los dos, una puerta que se corre de lado a lado.
///
/// La puerta es una ventana al campo, con la invitación a pasar al otro lado.
class PuertaCorrediza extends StatefulWidget {
  const PuertaCorrediza({
    super.key,
    required this.avance,
    required this.ingreso,
    required this.registro,
    required this.alCambiar,
  });

  /// Cuánto tarda la puerta en cruzar.
  static const duracion = Duration(milliseconds: 950);

  /// Sale con calma y frena de a poco, igual de ida que de vuelta.
  static const curva = Cubic(.6, 0, .16, 1);

  /// 0 deja ver el ingreso y 1 deja ver el registro.
  final Animation<double> avance;
  final Widget ingreso;
  final Widget registro;

  /// Recibe `true` para ir a crear cuenta.
  final ValueChanged<bool> alCambiar;

  @override
  State<PuertaCorrediza> createState() => _PuertaCorredizaState();
}

class _PuertaCorredizaState extends State<PuertaCorrediza> {
  /// Dónde está la puerta para el paisaje: 1 a la derecha.
  late final Animation<double> _lugar = ReverseAnimation(widget.avance);

  late final Widget _paisaje = PaisajeAcceso(
    key: const Key('imagen_puerta'),
    avance: _lugar,
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, espacio) {
        final mitad = espacio.maxWidth / 2;
        // Se arman una sola vez: al correr la puerta no se vuelven a dibujar.
        final izquierda = _Lado(child: widget.ingreso);
        final derecha = _Lado(child: widget.registro);
        return AnimatedBuilder(
          animation: widget.avance,
          builder: (context, _) {
            final t = widget.avance.value;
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
                    offstage: t == 1,
                    child: ExcludeFocus(
                      excluding: t > .5,
                      // Los campos acompañan un poco a la puerta.
                      child: Transform.translate(
                        offset: Offset(-48 * t, 0),
                        child: izquierda,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: mitad,
                  child: Offstage(
                    offstage: t == 0,
                    child: ExcludeFocus(
                      excluding: t <= .5,
                      child: Transform.translate(
                        offset: Offset(48 * (1 - t), 0),
                        child: derecha,
                      ),
                    ),
                  ),
                ),
                // Se traslada en vez de cambiar de medida: no hay que volver a
                // acomodar nada en cada cuadro.
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: mitad,
                  child: Transform.translate(
                    offset: Offset(mitad * (1 - t), 0),
                    child: Stack(
                      key: const Key('puerta'),
                      fit: StackFit.expand,
                      children: [
                        _paisaje,
                        // Primero se va un texto y después llega el otro.
                        _Invitacion(
                          visible: 1 - const Interval(0, .4).transform(t),
                          desplazo: -40 * t,
                          titulo: context.textos.accesoSinCuenta,
                          frase: context.textos.accesoCreaLaTuya,
                          boton: context.textos.accesoCrearCuenta,
                          alPulsar: () => widget.alCambiar(true),
                        ),
                        _Invitacion(
                          visible: const Interval(.6, 1).transform(t),
                          desplazo: 40 * (1 - t),
                          titulo: context.textos.accesoYaTienesCuenta,
                          frase: context.textos.accesoEntraYSigue,
                          boton: context.textos.accesoIniciarSesion,
                          alPulsar: () => widget.alCambiar(false),
                        ),
                      ],
                    ),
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

/// El título, la frase y el botón, al centro, sobre la sombra del paisaje.
class _Invitacion extends StatelessWidget {
  const _Invitacion({
    required this.visible,
    required this.desplazo,
    required this.titulo,
    required this.frase,
    required this.boton,
    required this.alPulsar,
  });

  /// De 0 (no está) a 1.
  final double visible;
  final double desplazo;
  final String titulo;
  final String frase;
  final String boton;
  final VoidCallback alPulsar;

  static const _verde = Color(0xFF1B3F26);
  static const _crema = Color(0xFFFFF8E6);
  static const _sombra = [
    Shadow(color: Color(0x99101F12), blurRadius: 14, offset: Offset(0, 2)),
  ];

  @override
  Widget build(BuildContext context) {
    if (visible <= 0) return const SizedBox.shrink();
    return Opacity(
      opacity: visible,
      child: Transform.translate(
        offset: Offset(desplazo, 0),
        child: Align(
          alignment: const Alignment(0, -.01),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      fontFamily: 'NotoSerif',
                      fontSize: 30,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: _crema,
                      shadows: _sombra,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // Ancho corto para que no sobre una palabra sola.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: Text(
                    frase,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'NotoSerif',
                      fontSize: 16,
                      height: 1.45,
                      color: _crema,
                      shadows: _sombra,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: alPulsar,
                  style: FilledButton.styleFrom(
                    backgroundColor: _crema,
                    foregroundColor: _verde,
                    shape: const StadiumBorder(),
                    elevation: 0,
                    minimumSize: const Size(170, 48),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        boton,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.arrow_forward_rounded, size: 19),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
