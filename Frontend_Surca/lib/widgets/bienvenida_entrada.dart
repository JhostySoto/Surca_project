import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/traductor.dart';
import '../models/usuario.dart';
import '../theme/app_theme.dart';
import 'logo_en_circulo.dart';

/// La apertura que se ve un momento al ingresar como administrador, productor
/// o repartidor. El consumidor entra directo al catálogo. Se salta al tocar.
class BienvenidaEntrada extends StatefulWidget {
  const BienvenidaEntrada({
    super.key,
    required this.rol,
    required this.alTerminar,
  });

  /// En las pruebas se apaga para que no tape las pantallas.
  static bool activa = true;

  static const duracion = Duration(milliseconds: 2400);

  final Rol rol;
  final VoidCallback alTerminar;

  /// Se pone encima de todo, sin estorbar a la navegación de debajo.
  static void mostrar(OverlayState capa, {required Rol rol}) {
    if (!activa || rol == Rol.comprador) return;
    late final OverlayEntry entrada;
    entrada = OverlayEntry(
      builder: (_) => BienvenidaEntrada(
        rol: rol,
        alTerminar: () {
          entrada.remove();
          entrada.dispose();
        },
      ),
    );
    capa.insert(entrada);
  }

  @override
  State<BienvenidaEntrada> createState() => _BienvenidaEntradaState();
}

class _BienvenidaEntradaState extends State<BienvenidaEntrada>
    with TickerProviderStateMixin {
  late final _movimiento = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    reverseDuration: const Duration(milliseconds: 350),
  )..forward();
  late final Timer _espera;

  /// Marca el vaivén de las ondas y el latido del brillo.
  late final _vida = AnimationController(
    vsync: this,
    duration: BienvenidaEntrada.duracion + const Duration(milliseconds: 400),
  )..forward();
  bool _saliendo = false;

  @override
  void initState() {
    super.initState();
    _espera = Timer(BienvenidaEntrada.duracion, _salir);
  }

  Future<void> _salir() async {
    if (_saliendo) return;
    _saliendo = true;
    _espera.cancel();
    await _movimiento.reverse();
    if (mounted) widget.alTerminar();
  }

  @override
  void dispose() {
    _espera.cancel();
    _movimiento.dispose();
    _vida.dispose();
    super.dispose();
  }

  /// Un grupo de ondas que va y vuelve un poco.
  Widget _onda(int grupo, Offset recorrido) => AnimatedBuilder(
    animation: _vida,
    builder: (context, hijo) => Transform.translate(
      offset: recorrido * math.sin(_vida.value * math.pi * 2.4 + grupo),
      child: hijo,
    ),
    child: RepaintBoundary(child: CustomPaint(painter: _Surcos(grupo))),
  );

  @override
  Widget build(BuildContext context) {
    final crece = CurvedAnimation(
      parent: _movimiento,
      curve: Curves.easeOutBack,
    );
    final sube = CurvedAnimation(
      parent: _movimiento,
      curve: const Interval(.35, 1, curve: Curves.easeOut),
    );
    final quien = switch (widget.rol) {
      Rol.admin => 'Administrador'.tr,
      Rol.superadmin => 'Superadministrador'.tr,
      Rol.repartidor => 'Repartidor'.tr,
      _ => 'Productor'.tr,
    };
    return FadeTransition(
      opacity: _movimiento,
      child: Material(
        color: const Color(0xFF17341F),
        child: InkWell(
          key: const Key('bienvenida_entrada'),
          onTap: _salir,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Cada grupo de ondas se dibuja una sola vez y luego solo se
              // desplaza, para que no pese en el teléfono.
              const RepaintBoundary(child: CustomPaint(painter: _Fondo())),
              _onda(0, const Offset(18, -10)),
              _onda(1, const Offset(-14, 16)),
              _onda(2, const Offset(22, 8)),
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ScaleTransition(
                          scale: Tween(begin: .6, end: 1.0).animate(crece),
                          child: _LogoConBrillo(latido: _vida),
                        ),
                        const SizedBox(height: 28),
                        FadeTransition(
                          opacity: sube,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0, .6),
                              end: Offset.zero,
                            ).animate(sube),
                            child: Text(
                              '¡Bienvenido, {0}!'.trCon([quien]),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: SurcaFijos.crema,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// El logo con un aro dorado cuyo brillo sube y baja.
class _LogoConBrillo extends StatelessWidget {
  const _LogoConBrillo({required this.latido});

  final Animation<double> latido;

  static const _dorado = Color(0xFFF6E7A8);

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: FadeTransition(
          opacity: latido.drive(const _Pulso()),
          child: RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  for (final (difusion, extra) in const [
                    (14.0, 1.0),
                    (48.0, 8.0),
                  ])
                    BoxShadow(
                      color: _dorado.withValues(alpha: 0.75),
                      blurRadius: difusion,
                      spreadRadius: extra,
                      blurStyle: BlurStyle.outer,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _dorado, width: 2.5),
        ),
        child: const LogoEnCirculo(diametro: 150),
      ),
    ],
  );
}

/// Tres latidos suaves entre medio brillo y brillo completo.
class _Pulso extends Animatable<double> {
  const _Pulso();

  @override
  double transform(double t) => .75 - .25 * math.cos(t * math.pi * 6);
}

/// El verde de fondo, un poco más claro en el centro.
class _Fondo extends CustomPainter {
  const _Fondo();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, -.15),
        radius: .9,
        colors: [Color(0xFF2A4F30), Color(0xFF17341F)],
      ).createShader(Offset.zero & size),
  );

  @override
  bool shouldRepaint(_Fondo anterior) => false;
}

/// Los surcos del fondo: franjas onduladas arriba a la derecha y abajo, con
/// algunas líneas punteadas como filas de siembra.
class _Surcos extends CustomPainter {
  const _Surcos(this.grupo);

  /// 0 arriba a la derecha, 1 abajo a la izquierda, 2 abajo a la derecha.
  final int grupo;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0x40A9C79A);
    final punteada = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0x70E9DDA6);
    final franja = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x1F6FA56A);

    // Cada grupo repite la misma curva, corrida un poco, como curvas de nivel.
    void trazar(Path curva, Offset paso, int lineas) {
      final ancho = paso.distance * lineas * .55;
      canvas.drawPath(
        curva.shift(paso * (lineas * .45)),
        franja..strokeWidth = ancho,
      );
      for (var i = 0; i < lineas; i++) {
        final camino = curva.shift(paso * i.toDouble());
        if (i == lineas ~/ 2) {
          for (final tramo in camino.computeMetrics()) {
            for (var d = 0.0; d < tramo.length; d += 14) {
              canvas.drawPath(tramo.extractPath(d, d + 7), punteada);
            }
          }
        } else {
          canvas.drawPath(camino, linea);
        }
      }
    }

    final paso = h * .03;
    switch (grupo) {
      case 0:
        trazar(
          Path()
            ..moveTo(w * .54, -h * .06)
            ..cubicTo(w * .60, h * .24, w * .80, h * .02, w * .86, h * .22)
            ..cubicTo(w * .91, h * .40, w * .97, h * .36, w * 1.1, h * .46),
          Offset(paso * .9, -paso * .8),
          7,
        );
      case 1:
        trazar(
          Path()
            ..moveTo(-w * .08, h * .50)
            ..cubicTo(w * .14, h * .46, w * .10, h * .76, w * .28, h * .82)
            ..cubicTo(w * .44, h * .87, w * .42, h * .98, w * .56, h * 1.06),
          Offset(-paso * .35, paso),
          8,
        );
      default:
        trazar(
          Path()
            ..moveTo(w * .42, h * 1.04)
            ..cubicTo(w * .58, h * .76, w * .76, h * .66, w * 1.08, h * .65),
          Offset(paso * .45, paso),
          8,
        );
    }
  }

  @override
  bool shouldRepaint(_Surcos anterior) => anterior.grupo != grupo;
}
