import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../recursos/imagenes.dart';

/// La ilustración del campo con viento. Va por capas: el cielo, las nubes que
/// lo cruzan, la tierra (donde las ráfagas doblan los maizales) y los
/// agricultores trabajando.
class CampoAnimado extends StatefulWidget {
  const CampoAnimado({super.key, required this.vista});

  /// Qué parte se ve a lo ancho: -1 el extremo izquierdo y 1 el derecho.
  final double vista;

  /// Las pruebas lo dejan quieto: un movimiento sin fin no dejaría terminar a
  /// `pumpAndSettle`.
  static bool animar = true;

  static const tierra = Imagenes.campoTierra;
  static const nubes = Imagenes.campoNubes;
  static const gente = Imagenes.campoGente;

  @override
  State<CampoAnimado> createState() => _CampoAnimadoState();
}

/// Lo que dura una vuelta, en segundos. Cada movimiento se repite un número
/// entero de veces en ella, así no se nota el salto.
const _vuelta = 96;

class _CampoAnimadoState extends State<CampoAnimado>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tiempo = AnimationController(
    vsync: this,
    duration: const Duration(seconds: _vuelta),
  );

  final _capas = <String, ui.Image>{};
  final _oyentes = <(ImageStream, ImageStreamListener)>[];
  final _malla = _Malla();
  Paint? _pintura;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_oyentes.isEmpty) {
      for (final archivo in const [
        CampoAnimado.tierra,
        CampoAnimado.nubes,
        CampoAnimado.gente,
      ]) {
        final flujo = AssetImage(archivo)
            .resolve(createLocalImageConfiguration(context));
        final oyente = ImageStreamListener((info, _) {
          setState(() {
            _capas[archivo]?.dispose();
            _capas[archivo] = info.image;
            if (archivo == CampoAnimado.tierra) {
              // El pincel con la tierra se arma una sola vez.
              _pintura = Paint()
                ..shader = ui.ImageShader(
                  info.image,
                  TileMode.clamp,
                  TileMode.clamp,
                  Matrix4.identity().storage,
                  filterQuality: FilterQuality.medium,
                );
            }
          });
        });
        flujo.addListener(oyente);
        _oyentes.add((flujo, oyente));
      }
    }
    if (CampoAnimado.animar && !MediaQuery.disableAnimationsOf(context)) {
      if (!_tiempo.isAnimating) _tiempo.repeat();
    } else {
      _tiempo.stop();
    }
  }

  @override
  void dispose() {
    for (final (flujo, oyente) in _oyentes) {
      flujo.removeListener(oyente);
    }
    for (final imagen in _capas.values) {
      imagen.dispose();
    }
    _tiempo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF9CC9BE),
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _capas.length < 3
            ? null
            : _Pintor(
                _capas[CampoAnimado.tierra]!,
                _capas[CampoAnimado.nubes]!,
                _capas[CampoAnimado.gente]!,
                _pintura!,
                _malla,
                _tiempo,
                widget.vista,
              ),
      ),
    ),
  );
}

// --- El plano ----------------------------------------------------------------

/// Medidas de la ilustración sobre las que está puesto todo.
const _ancho = 1344.0;
const _alto = 756.0;
const _columnas = 112;
const _filas = 64;

/// El valor de una línea quebrada en [v].
double _linea(List<(double, double)> puntos, double v) {
  if (v <= puntos.first.$1) return puntos.first.$2;
  for (var i = 1; i < puntos.length; i++) {
    final (b, vb) = puntos[i];
    if (v > b) continue;
    final (a, va) = puntos[i - 1];
    return va + (vb - va) * (v - a) / (b - a);
  }
  return puntos.last.$2;
}

double _entre(double v) => v.clamp(0.0, 1.0);

/// Las puntas del maizal a cada lado, y hasta dónde llega junto al camino.
const _puntasIzq = [
  (0.0, 390.0),
  (110.0, 405.0),
  (300.0, 432.0),
  (440.0, 462.0),
  (645.0, 495.0),
];
const _puntasDer = [
  (755.0, 488.0),
  (900.0, 465.0),
  (1000.0, 448.0),
  (1100.0, 425.0),
  (1200.0, 410.0),
  (1344.0, 390.0),
];
const _bordeIzq = [
  (495.0, 645.0),
  (525.0, 640.0),
  (640.0, 500.0),
  (756.0, 370.0),
];
const _bordeDer = [
  (488.0, 755.0),
  (522.0, 765.0),
  (645.0, 930.0),
  (756.0, 1080.0),
];

/// Cuánto le toca a cada punto de la malla. Se calcula una sola vez.
class _Malla {
  _Malla() {
    final indices = <int>[];
    for (var f = 0; f < _filas; f++) {
      for (var c = 0; c < _columnas; c++) {
        final i = f * (_columnas + 1) + c;
        indices.addAll([
          i,
          i + 1,
          i + _columnas + 1,
          i + 1,
          i + _columnas + 2,
          i + _columnas + 1,
        ]);
      }
    }
    this.indices = Uint16List.fromList(indices);

    const n = (_columnas + 1) * (_filas + 1);
    base = Float32List(n * 2);
    maiz = Float32List(n);
    punta = Float32List(n);
    var i = 0;
    for (var f = 0; f <= _filas; f++) {
      for (var c = 0; c <= _columnas; c++, i++) {
        final p = Offset(_ancho * c / _columnas, _alto * f / _filas);
        base[i * 2] = p.dx;
        base[i * 2 + 1] = p.dy;

        // En la orilla del dibujo nada se mueve.
        final libre = _entre(
          [p.dx, _ancho - p.dx, _alto - p.dy].reduce(math.min) / 30,
        );

        // El maizal: firme en la raíz y suelto en las puntas.
        final izq = p.dx < 700;
        final tope = _linea(izq ? _puntasIzq : _puntasDer, p.dx);
        final orilla = _linea(izq ? _bordeIzq : _bordeDer, p.dy);
        final dentro =
            _entre((p.dy - tope + 16) / 16) *
            _entre((izq ? orilla - p.dx : p.dx - orilla) / 28 + .3);
        final altura = _entre((790 - p.dy) / (790 - tope));
        // Las plantas lejanas, junto al camino, se ven más pequeñas.
        final cerca = .45 + .55 * _entre((p.dx - 690).abs() / 690);
        maiz[i] =
            14 * math.pow(altura, 1.4).toDouble() * cerca * dentro * libre;
        punta[i] = (.35 + .65 * altura) * cerca * dentro * libre;
      }
    }
  }

  late final Uint16List indices;
  late final Float32List base, maiz, punta;

  /// Los puntos ya movidos para el segundo [s].
  Float32List mecer(double s) {
    // Vueltas por segundo que caben enteras en el ciclo.
    final w = 2 * math.pi * s / _vuelta;
    final rafaga1 = w * 13, rafaga2 = w * 23;
    final vaiven = w * 71, temblor = w * 197;
    final movidos = Float32List.fromList(base);
    for (var i = 0; i < maiz.length; i++) {
      final x = base[i * 2], y = base[i * 2 + 1];
      if (punta[i] == 0) continue;
      // Ráfagas de distinto ritmo que cruzan de izquierda a derecha.
      final viento =
          .55 +
          .30 * math.sin(rafaga1 - x * .0052 - y * .0021) +
          .15 * math.sin(rafaga2 - x * .0113 + y * .0047 + 1.7);
      var dx = 0.0, dy = 0.0;
      if (punta[i] > 0) {
        // Cada mata tiene su propio compás.
        final propio = 1.4 * math.sin(x * .083) + .7 * math.sin(y * .047);
        final doblez =
            (viento - .45) * 1.25 +
            math.sin(vaiven - x * .012 + propio) * (.16 + .30 * viento);
        dx = maiz[i] * doblez;
        dy = dx.abs() * .16;
        final hoja = 1.6 * punta[i] * viento;
        dx += hoja * math.sin(temblor + x * .19 + y * .13);
        dy += hoja * .7 * math.sin(temblor * 1 + x * .11 - y * .21 + 2);
      }
      movidos[i * 2] += dx;
      movidos[i * 2 + 1] += dy;
    }
    return movidos;
  }
}

/// Las nubes: cuál de la hoja es, dónde empieza, a qué altura, su tamaño y
/// cuántas veces cruza el cielo en cada vuelta.
const _recortes = [
  Rect.fromLTWH(0, 0, 600, 184),
  Rect.fromLTWH(0, 188, 460, 152),
  Rect.fromLTWH(0, 344, 320, 112),
];

/// La hoja de nubes está al doble del tamaño del plano.
const _nitidez = 2.0;

/// Cada nube sale dos veces, separada media pista: así van despacio y la vuelta
/// cierra sin saltos. Cuál es, dónde empieza, a qué altura y su tamaño.
const _cielo = <(int, double, double, double)>[
  (0, 100, 6, 1.0),
  (2, 470, 76, 1.0),
  (1, 720, 30, .95),
];
const _carril = 1900.0;

/// Los agricultores: qué franja del recorte ocupa cada uno y su compás (las
/// veces que se repiten dos ondas en cada vuelta, y por dónde empiezan).
const _agricultores = [
  (0.0, .332, (5, 12, 0.4)),
  (.332, .580, (4, 9, 2.6)),
  (.580, 1.0, (3, 11, 4.4)),
];

/// El cuadro (de 0 a 47) en que está un agricultor en el segundo [s]: se queda
/// un rato en una postura y pasa despacio a la otra.
double _pose(double s, (int, int, double) ritmo) {
  final (lento, rapido, inicio) = ritmo;
  final w = 2 * math.pi * s / _vuelta;
  final onda =
      math.sin(w * lento + inicio) + .45 * math.sin(w * rapido + inicio * 2);
  final empuje = math.exp(2.4 * onda);
  return 47 * empuje / (empuje + 1 / empuje);
}

class _Pintor extends CustomPainter {
  _Pintor(
    this.tierra,
    this.nubes,
    this.gente,
    this.pintura,
    this.malla,
    this.tiempo,
    this.vista,
  ) : super(repaint: tiempo);

  final ui.Image tierra, nubes, gente;
  final Paint pintura;
  final _Malla malla;
  final Animation<double> tiempo;
  final double vista;

  @override
  void paint(Canvas canvas, Size size) {
    final t = tiempo.value;
    final segundos = t * _vuelta;
    final escala = math.max(size.width / _ancho, size.height / _alto);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(
        (size.width - _ancho * escala) * (vista + 1) / 2,
        (size.height - _alto * escala) * .6,
      )
      ..scale(escala);
    final suave = Paint()..filterQuality = FilterQuality.medium;

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _ancho, 260),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(0, 210),
          const [Color(0xFF4AA2A9), Color(0xFF66B3AE), Color(0xFFA6CFC0)],
          const [0, .45, 1],
        ),
    );

    for (final (cual, inicio, alto, talla) in _cielo) {
      final recorte = _recortes[cual];
      for (final turno in const [0.0, _carril / 2]) {
        final x = (inicio + turno + _carril / 2 * t) % _carril - 470;
        canvas.drawImageRect(
          nubes,
          recorte,
          Rect.fromLTWH(
            x,
            alto,
            recorte.width * talla / _nitidez,
            recorte.height * talla / _nitidez,
          ),
          suave,
        );
      }
    }

    final textura = Float32List(malla.base.length);
    final ex = tierra.width / _ancho, ey = tierra.height / _alto;
    for (var i = 0; i < textura.length; i += 2) {
      textura[i] = malla.base[i] * ex;
      textura[i + 1] = malla.base[i + 1] * ey;
    }
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      malla.mecer(segundos),
      textureCoordinates: textura,
      indices: malla.indices,
    );
    canvas.drawVertices(vertices, BlendMode.srcOver, pintura);
    vertices.dispose();

    // Cada agricultor va a su ritmo, así no se nota que el dibujo se repite.
    final w = gente.width / 6, h = gente.height / 8;
    const sitio = Rect.fromLTWH(870, 372, 270, 104);
    for (final (desde, hasta, ritmo) in _agricultores) {
      final pose = _pose(segundos, ritmo);
      final antes = pose.floor();
      // Un cuadro se funde con el siguiente, sin saltos.
      for (final (cuadro, peso) in [
        (antes, 1.0),
        (math.min(antes + 1, 47), pose - antes),
      ]) {
        canvas.drawImageRect(
          gente,
          Rect.fromLTRB(
            (cuadro % 6 + desde) * w,
            (cuadro ~/ 6) * h,
            (cuadro % 6 + hasta) * w,
            (cuadro ~/ 6 + 1) * h,
          ),
          Rect.fromLTRB(
            sitio.left + sitio.width * desde,
            sitio.top,
            sitio.left + sitio.width * hasta,
            sitio.bottom,
          ),
          Paint()
            ..filterQuality = FilterQuality.medium
            ..color = Color.fromRGBO(0, 0, 0, peso),
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Pintor anterior) =>
      anterior.vista != vista ||
      anterior.tierra != tierra ||
      anterior.nubes != nubes ||
      anterior.gente != gente;
}
