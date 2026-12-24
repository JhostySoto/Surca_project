import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import '../theme/app_theme.dart';
import 'repartidor/colores_reparto.dart';

/// Una sección de la barra de abajo.
typedef Seccion = ({IconData icono, String texto});

/// Barra verde de abajo. La marca de la sección elegida se desliza como un
/// líquido: la parte delantera sale primero, se estira y la cola la alcanza.
class BarraLiquida extends StatefulWidget {
  const BarraLiquida({
    super.key,
    required this.secciones,
    required this.actual,
    required this.alElegir,
    this.avisos = const {},
  });

  final List<Seccion> secciones;
  final int actual;
  final ValueChanged<int> alElegir;

  /// Globito rojo por sección: con número, o vacío para mostrar solo un punto.
  final Map<int, String> avisos;

  @override
  State<BarraLiquida> createState() => _BarraLiquidaState();
}

class _BarraLiquidaState extends State<BarraLiquida>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
    value: 1,
  );

  // Posiciones medidas en "secciones": 0 es la primera, 1 la segunda, etc.
  late double _desdeIzquierda = widget.actual.toDouble();
  late double _desdeDerecha = widget.actual.toDouble();

  @override
  void didUpdateWidget(BarraLiquida anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.actual == widget.actual) return;
    // Si se toca otra vez a medio camino, sigue desde donde va.
    final (izquierda, derecha) = _bordes(anterior.actual);
    _desdeIzquierda = izquierda;
    _desdeDerecha = derecha;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Dónde están ahora los dos extremos de la marca.
  (double, double) _bordes(int destino) {
    const delante = Interval(0, 0.62, curve: Curves.easeInOutCubic);
    const detras = Interval(0.18, 1, curve: Cubic(0.5, 0, 0.3, 1.25));
    final t = _controller.value;
    final haciaDerecha = destino >= (_desdeIzquierda + _desdeDerecha) / 2;
    final izquierda = (haciaDerecha ? detras : delante).transform(t);
    final derecha = (haciaDerecha ? delante : detras).transform(t);
    return (
      lerpDouble(_desdeIzquierda, destino.toDouble(), izquierda)!,
      lerpDouble(_desdeDerecha, destino.toDouble(), derecha)!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SurcaFijos.verdeOscuro,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final (izquierda, derecha) = _bordes(widget.actual);
              return CustomPaint(
                painter: _PintorGotaBarra(
                  izquierda,
                  derecha,
                  widget.secciones.length,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < widget.secciones.length; i++)
                      _boton(i, izquierda, derecha),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _boton(int i, double izquierda, double derecha) {
    final seccion = widget.secciones[i];
    final elegida = widget.actual == i;
    // Cuánto cubre la marca a este ícono, para ir cambiando su color.
    final distancia = math.max(
      0.0,
      math.max(
        math.min(izquierda, derecha) - i,
        i - math.max(izquierda, derecha),
      ),
    );
    final double cubierto = (1.0 - distancia * 3).clamp(0.0, 1.0);
    final aviso = widget.avisos[i];
    Widget icono = Icon(
      seccion.icono,
      color: Color.lerp(
        SurcaFijos.verdeSuave,
        SurcaFijos.verdeOscuro,
        cubierto,
      ),
    );
    if (aviso != null) {
      icono = Badge(
        label: aviso.isEmpty ? null : Text(aviso),
        backgroundColor: tonoRojo(context).letra,
        textColor: tonoRojo(context).fondo,
        child: icono,
      );
    }
    return Expanded(
      child: Semantics(
        button: true,
        selected: elegida,
        child: InkResponse(
          onTap: () => widget.alElegir(i),
          radius: 44,
          // Un brillo leve para que no tape el efecto líquido.
          splashColor: ColoresMarca.brilloBarra,
          highlightColor: ColoresMarca.transparente,
          child: Column(
            children: [
              SizedBox(height: 48, child: Center(child: icono)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    seccion.texto,
                    maxLines: 1,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.2),
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.1,
                      color: elegida
                          ? SurcaFijos.crema
                          : ColoresMarca.textoBarra,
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

/// Dibuja la marca líquida: dos gotas unidas por un cuello que se adelgaza.
class _PintorGotaBarra extends CustomPainter {
  const _PintorGotaBarra(this.izquierda, this.derecha, this.total);

  final double izquierda;
  final double derecha;
  final int total;

  @override
  void paint(Canvas canvas, Size size) {
    const centroY = 24.0;
    const radio = 16.0;
    // Quieta mide 64 de ancho: dos círculos separados 32.
    final ancho = size.width / total;
    final xa = (izquierda + 0.5) * ancho - radio;
    final xb = (derecha + 0.5) * ancho + radio;
    final x1 = math.min(xa, xb - 2);
    final x2 = math.max(xb, xa + 2);
    // Cuánto se estiró respecto a su tamaño normal.
    final estirado = ((x2 - x1 - radio * 2) / (ancho * 1.2)).clamp(0.0, 1.0);

    // Al viajar a la derecha la cola es la gota izquierda, y al revés.
    final movimiento = derecha - izquierda;
    final colaIzquierda = movimiento > 0.02;
    final r1 = radio * (1 - (colaIzquierda ? 0.35 : 0.08) * estirado);
    final r2 = radio * (1 - (colaIzquierda ? 0.08 : 0.35) * estirado);
    final cuello = radio * (1 - 0.45 * estirado);
    final medio = (x1 + x2) / 2;

    final pintura = Paint()..color = SurcaFijos.verdeSuave;
    canvas.drawPath(
      Path()
        ..moveTo(x1, centroY - r1)
        ..quadraticBezierTo(
          medio,
          centroY - 2 * cuello + radio,
          x2,
          centroY - r2,
        )
        ..arcToPoint(Offset(x2, centroY + r2), radius: Radius.circular(r2))
        ..quadraticBezierTo(
          medio,
          centroY + 2 * cuello - radio,
          x1,
          centroY + r1,
        )
        ..arcToPoint(Offset(x1, centroY - r1), radius: Radius.circular(r1))
        ..close(),
      pintura,
    );

    // Una gotita que se desprende de la cola.
    if (estirado > 0.25) {
      final cola = colaIzquierda ? x1 - r1 : x2 + r2;
      final lado = colaIzquierda ? -1.0 : 1.0;
      canvas.drawCircle(
        Offset(cola + lado * 9 * estirado, centroY),
        4.5 * (estirado - 0.25),
        pintura,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorGotaBarra anterior) =>
      anterior.izquierda != izquierda ||
      anterior.derecha != derecha ||
      anterior.total != total;
}
