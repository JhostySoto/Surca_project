import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// El paisaje de la puerta del ingreso en computadora. Es una sola imagen ancha:
/// al registrarse se ve el lado de la cosecha y al ingresar, el de las terrazas
/// al amanecer. La puerta es la ventana que lo recorre de un lado al otro.
///
/// Encima van unas nubes que se mueven.
class PaisajeAcceso extends StatefulWidget {
  const PaisajeAcceso({
    super.key,
    this.avance = const AlwaysStoppedAnimation(1),
  });

  /// Dónde está la puerta: 0 a la izquierda (registro) y 1 a la derecha
  /// (ingreso).
  final Animation<double> avance;

  /// Las pruebas lo dejan quieto: un movimiento sin fin no dejaría terminar a
  /// `pumpAndSettle`.
  static bool animar = true;

  @override
  State<PaisajeAcceso> createState() => _PaisajeAccesoState();
}

class _PaisajeAccesoState extends State<PaisajeAcceso>
    with SingleTickerProviderStateMixin {
  /// Las nubes y las aves.
  late final AnimationController _tiempo = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 50),
  );

  bool _conMovimiento = false;

  @override
  void initState() {
    super.initState();
    widget.avance.addStatusListener(_alMoverPuerta);
  }

  @override
  void didUpdateWidget(PaisajeAcceso anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.avance != widget.avance) {
      anterior.avance.removeStatusListener(_alMoverPuerta);
      widget.avance.addStatusListener(_alMoverPuerta);
    }
  }

  /// Todo espera mientras corre la puerta: todo el esfuerzo va al cambio.
  void _alMoverPuerta(AnimationStatus estado) {
    if (!_conMovimiento) return;
    if (estado.isAnimating) {
      _tiempo.stop();
    } else {
      _tiempo.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _conMovimiento =
        PaisajeAcceso.animar && !MediaQuery.disableAnimationsOf(context);
    if (_conMovimiento) {
      if (!_tiempo.isAnimating) _tiempo.repeat();
    } else {
      _tiempo
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    widget.avance.removeStatusListener(_alMoverPuerta);
    _tiempo.dispose();
    super.dispose();
  }

  /// La imagen y, en sus puntos, dónde empieza cada vista.
  static const _imagen = 'assets/images/paisaje_acceso.webp';
  static const _ancho = 1493.0;
  static const _alto = 640.0;
  static const _desdeRegistro = 72.0;
  static const _desdeIngreso = 985.0;

  Widget _fondo() => LayoutBuilder(
    builder: (context, medidas) {
      final puerta = medidas.biggest;
      final escala = math.max(puerta.height / _alto, puerta.width / _ancho);
      final ancho = _ancho * escala;
      double orilla(double desde) =>
          math.min(desde * escala, ancho - puerta.width);
      final de = orilla(_desdeRegistro);
      final a = orilla(_desdeIngreso);
      return AnimatedBuilder(
        animation: widget.avance,
        // La imagen no se vuelve a dibujar: solo cambia de lugar.
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          minWidth: ancho,
          maxWidth: ancho,
          minHeight: _alto * escala,
          maxHeight: _alto * escala,
          child: const RepaintBoundary(child: _Lamina(AssetImage(_imagen))),
        ),
        builder: (context, child) => Transform.translate(
          offset: Offset(-(de + (a - de) * widget.avance.value), 0),
          child: child,
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // El color del cielo, mientras carga la imagen.
          const ColoredBox(color: Color(0xFFD9E5DA)),
          _fondo(),
          const _Sombra(),
          RepaintBoundary(child: CustomPaint(painter: _Nubes(_tiempo))),
        ],
      ),
    ),
  );
}

/// Prepara la imagen una sola vez al tamaño en que se ve. En la web, mover la
/// imagen original obliga a reducirla en cada cuadro y la puerta se traba.
class _Lamina extends StatefulWidget {
  const _Lamina(this.origen);

  final ImageProvider origen;

  @override
  State<_Lamina> createState() => _LaminaState();
}

class _LaminaState extends State<_Lamina> {
  ImageStream? _flujo;
  late final ImageStreamListener _alCargar = ImageStreamListener((info, _) {
    setState(() {
      _original?.dispose();
      _original = info;
      _soltar();
    });
  });

  ImageInfo? _original;
  ui.Image? _lista;
  Size? _medida;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final flujo = widget.origen.resolve(createLocalImageConfiguration(context));
    if (flujo.key == _flujo?.key) return;
    _flujo?.removeListener(_alCargar);
    _flujo = flujo..addListener(_alCargar);
  }

  void _soltar() {
    _lista?.dispose();
    _lista = null;
  }

  ui.Image _preparar(ui.Image original, Size pixeles) {
    final guardada = _lista;
    if (guardada != null && _medida == pixeles) return guardada;
    final grabadora = ui.PictureRecorder();
    Canvas(grabadora).drawImageRect(
      original,
      Offset.zero & Size(original.width.toDouble(), original.height.toDouble()),
      Offset.zero & pixeles,
      Paint()..filterQuality = FilterQuality.medium,
    );
    final dibujo = grabadora.endRecording();
    final imagen = dibujo.toImageSync(
      math.max(1, pixeles.width.round()),
      math.max(1, pixeles.height.round()),
    );
    dibujo.dispose();
    _soltar();
    _medida = pixeles;
    return _lista = imagen;
  }

  @override
  void dispose() {
    _flujo?.removeListener(_alCargar);
    _original?.dispose();
    _soltar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, medidas) {
      final original = _original;
      if (original == null) return const SizedBox.expand();
      final pixeles = medidas.biggest * MediaQuery.devicePixelRatioOf(context);
      return RawImage(
        image: _preparar(original.image, pixeles),
        fit: BoxFit.fill,
      );
    },
  );
}

/// Sombra suave detrás del texto, para que las letras claras se lean.
class _Sombra extends StatelessWidget {
  const _Sombra();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0, -.02),
        radius: .58,
        colors: [Color(0x8C152F1B), Color(0x59152F1B), Color(0x00152F1B)],
        stops: [0, .55, 1],
      ),
    ),
  );
}

/// Nubes que cruzan el cielo de lado a lado.
class _Nubes extends CustomPainter {
  _Nubes(this.tiempo) : super(repaint: tiempo);

  final Animation<double> tiempo;

  /// Lugar de partida, altura y tamaño.
  static const _nubes = [
    (.02, .085, .13),
    (.30, .040, .09),
    (.55, .140, .08),
    (.78, .065, .15),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    for (final (u, v, s) in _nubes) {
      // Salen por la derecha y vuelven a entrar por la izquierda.
      final x = ((u + tiempo.value) % 1) * 1.5 - .25;
      _nube(canvas, Offset(x * w, v * h), s * w);
    }
  }

  /// Copos que se desvanecen hacia abajo.
  void _nube(Canvas canvas, Offset c, double s) {
    final nube = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(c.dx - s, c.dy - s * .16, c.dx + s, c.dy + s * .08),
          Radius.circular(s * .12),
        ),
      );
    for (final (dx, dy, r) in const [
      (-.48, -.14, .22),
      (-.10, -.24, .32),
      (.34, -.17, .25),
      (.66, -.08, .15),
    ]) {
      nube.addOval(
        Rect.fromCircle(center: c + Offset(dx, dy) * s, radius: r * s),
      );
    }
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(c.dx - s, c.dy - s, c.dx + s, c.dy + s * .08))
      ..drawPath(
        nube,
        Paint()
          ..shader =
              const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xB3FFFDF2),
                  Color(0x66FFF9E8),
                  Color(0x00FFF6DC),
                ],
                stops: [0, .55, 1],
              ).createShader(
                Rect.fromLTRB(
                  c.dx - s,
                  c.dy - s * .56,
                  c.dx + s,
                  c.dy + s * .08,
                ),
              ),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Nubes anterior) => false;
}
