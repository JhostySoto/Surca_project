import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

import 'plantas.dart';

/// Marca el ritmo del fondo. Pensado para teléfonos modestos: avanza 30 veces
/// por segundo (no en cada refresco de la pantalla) y se puede pausar.
class MovimientoFondo extends ValueNotifier<double> {
  MovimientoFondo() : super(0);

  static const cuadro = Duration(milliseconds: 33);

  /// Cuadros de una vuelta (unos 40 segundos). Después se repite sin salto.
  static const _porVuelta = 1200;

  Timer? _reloj;
  int _paso = 0;

  /// Empieza a moverse, o continúa donde se había pausado.
  void seguir() {
    _reloj ??= Timer.periodic(cuadro, (_) {
      _paso = (_paso + 1) % _porVuelta;
      value = _paso / _porVuelta;
    });
  }

  void pausar() {
    _reloj?.cancel();
    _reloj = null;
  }

  @override
  void dispose() {
    pausar();
    super.dispose();
  }
}

/// Fondo de la bienvenida: un campo dibujado como grabado, en verdes oscuros.
/// El cielo y las montañas están quietos; las colinas ondulan, pasa la neblina
/// y se mecen las ramas de arriba y los montes de abajo.
class FondoCampo extends StatefulWidget {
  const FondoCampo({super.key, required this.vaiven});

  /// Da una vuelta de 0 a 1 y se repite sin salto.
  final ValueListenable<double> vaiven;

  @override
  State<FondoCampo> createState() => _FondoCampoState();
}

class _FondoCampoState extends State<FondoCampo> {
  _Escena? _escena;

  /// Lo que no cambia se prepara solo cuando cambia el tamaño.
  _Escena _preparar(Size size, double densidad) {
    final actual = _escena;
    if (actual?.size == size && actual?.densidad == densidad) return actual!;
    actual?.dispose();
    return _escena = _Escena(size, densidad);
  }

  @override
  void dispose() {
    _escena?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final densidad = MediaQuery.devicePixelRatioOf(context);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, espacio) {
          final escena = _preparar(espacio.biggest, densidad);
          return Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(painter: _PintorPaisaje(escena)),
              ),
              RepaintBoundary(
                child: CustomPaint(
                  painter: _PintorViento(escena, widget.vaiven),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Forma y color de una colina. Las medidas van como parte de la pantalla.
class _Colina {
  const _Colina(
    this.filo,
    this.color,
    this.paso, {
    required this.arriba,
    required this.abajo,
    this.arboles = const [],
  });

  /// Inicio, dos puntos de control y fin de la cima.
  final List<double> filo;
  final int color;

  /// Separación entre surcos.
  final double paso;

  /// Franja de la pantalla que ocupa su imagen.
  final double arriba;
  final double abajo;

  /// Árboles que se mueven con ella: posición y tamaño.
  final List<(double, double, double)> arboles;
}

const _datosColinas = [
  _Colina(
    [-.05, .475, .12, .435, .34, .455, .62, .535],
    0xFF336B45,
    7,
    arriba: .41,
    abajo: .66,
    arboles: [(.05, .452, 15), (.11, .460, 11), (.18, .452, 9)],
  ),
  _Colina(
    [.40, .530, .62, .455, .84, .430, 1.05, .470],
    0xFF2D613F,
    7,
    arriba: .39,
    abajo: .66,
    arboles: [
      (.90, .435, 20),
      (.97, .450, 14),
      (.82, .452, 10),
      (.76, .545, 16),
      (.85, .560, 12),
      (.69, .560, 9),
    ],
  ),
  _Colina(
    [-.05, .575, .22, .525, .52, .575, 1.05, .650],
    0xFF1F482E,
    9.5,
    arriba: .52,
    abajo: .74,
  ),
  _Colina(
    [-.05, .720, .30, .665, .66, .640, 1.05, .600],
    0xFF2A5B3B,
    11,
    arriba: .57,
    abajo: .90,
  ),
  _Colina(
    [-.05, .830, .24, .795, .56, .870, 1.05, .800],
    0xFF173C25,
    13,
    arriba: .77,
    abajo: 1,
  ),
];

/// Lo que se prepara una sola vez para un tamaño de pantalla.
class _Escena {
  _Escena(this.size, this.densidad) {
    final w = size.width;
    final h = size.height;
    // El paisaje y cada colina se convierten en imágenes: tienen muchos trazos
    // y así en cada cuadro cuestan lo mismo que mover unas fotos.
    paisaje = _foto(
      Rect.fromLTWH(0, 0, w, h),
      (canvas) => _paisaje(canvas, w, h),
    );
    final azar = math.Random(5);
    for (final colina in _datosColinas) {
      // Solo la franja que se ve, con margen para que al moverse no se corte.
      final zona = Rect.fromLTRB(
        -margen,
        h * colina.arriba,
        w + margen,
        h * colina.abajo + margen,
      );
      colinas.add((
        zona,
        _foto(zona, (canvas) {
          _colina(canvas, w, h, colina, azar);
          _arboles(canvas, w, h, colina.arboles, azar);
        }),
      ));
    }
    neblina = _grabar(_banco);
    // Montes del primer plano, cada grupo como una imagen que se mece.
    for (final monte in montes(h)) {
      final zona = Rect.fromLTRB(
        -monte.ancho,
        -monte.alto * 1.2,
        monte.ancho,
        6,
      );
      plantas.add((
        Offset(w * monte.x, h + 4),
        zona,
        _foto(zona, monte.dibujar),
      ));
    }

    // Ramas: nacimiento, curva, punta, largo de hoja, ancho y cantidad.
    for (final (a, b, c, largo, ancho, hojas) in [
      // Hojas grandes en las esquinas de arriba.
      (
        const Offset(-24, -6),
        Offset(w * .16, h * .03),
        Offset(w * .36, h * .17),
        62.0,
        .20,
        8,
      ),
      (
        Offset(w + 24, -8),
        Offset(w * .80, h * .03),
        Offset(w * .64, h * .19),
        58.0,
        .20,
        8,
      ),
      (
        Offset(w * .70, -20),
        Offset(w * .96, h * .09),
        Offset(w * .86, h * .24),
        36.0,
        .17,
        9,
      ),
      // Ramitas delgadas a los costados.
      (
        Offset(-16, h * .12),
        Offset(w * .16, h * .17),
        Offset(w * .15, h * .31),
        30.0,
        .17,
        10,
      ),
      (
        Offset(-18, h * .36),
        Offset(w * .08, h * .31),
        Offset(w * .05, h * .24),
        24.0,
        .18,
        7,
      ),
      // Abajo.
      (
        Offset(w + 22, h * .80),
        Offset(w * .86, h * .72),
        Offset(w * .85, h * .58),
        46.0,
        .20,
        8,
      ),
      (
        Offset(-20, h * .72),
        Offset(w * .10, h * .68),
        Offset(w * .06, h * .58),
        28.0,
        .18,
        7,
      ),
    ]) {
      ramas.add((
        a,
        _grabar((canvas) => _rama(canvas, b - a, c - a, largo, ancho, hojas)),
      ));
    }
  }

  final Size size;
  final double densidad;
  late final ui.Image paisaje;
  late final ui.Picture neblina;

  /// Cada monte: dónde nace, su zona alrededor de ese punto y su imagen.
  final List<(Offset, Rect, ui.Image)> plantas = [];

  /// Cada colina: dónde va y su imagen, de la más lejana a la más cercana.
  final List<(Rect, ui.Image)> colinas = [];

  /// Espacio de más a los lados para el vaivén.
  static const margen = 18.0;

  /// En ventanas de computadora sobra espacio y se dibuja más paisaje.
  static bool _esAmplio(double w, double h) => w >= 600 && h >= 500;
  final List<(Offset, ui.Picture)> ramas = [];

  static const _fondo = ColoresMarca.verdeOscuro;
  static const _tinta = ColoresMarca.campoTinta;
  static const _luz = ColoresMarca.campoLuz;

  static ui.Picture _grabar(void Function(Canvas) dibujar) {
    final grabadora = ui.PictureRecorder();
    dibujar(Canvas(grabadora));
    return grabadora.endRecording();
  }

  /// Dibuja una zona de la pantalla y la guarda como imagen.
  ui.Image _foto(Rect zona, void Function(Canvas) dibujar) {
    final dibujo = _grabar((canvas) {
      canvas
        ..scale(densidad)
        ..translate(-zona.left, -zona.top);
      dibujar(canvas);
    });
    final imagen = dibujo.toImageSync(
      math.max(1, (zona.width * densidad).ceil()),
      math.max(1, (zona.height * densidad).ceil()),
    );
    dibujo.dispose();
    return imagen;
  }

  /// Banco de neblina de 200 de ancho.
  static void _banco(Canvas canvas) {
    canvas
      ..save()
      ..scale(100, 22)
      ..drawCircle(
        const Offset(1, 0),
        1,
        Paint()
          ..shader = ui.Gradient.radial(const Offset(1, 0), 1, const [
            ColoresMarca.brumaClara,
            ColoresMarca.brumaTransparente,
          ]),
      )
      ..restore();
  }

  static Paint _trazo(Color color, [double grosor = 1.3]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = grosor
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Hoja con su nervadura, como en un grabado.
  static void _hoja(
    Canvas canvas,
    Offset base,
    double angulo,
    double largo,
    double ancho,
  ) {
    final forma = Path()
      ..moveTo(0, 0)
      ..cubicTo(
        largo * .25,
        -largo * ancho * 1.5,
        largo * .68,
        -largo * ancho,
        largo,
        0,
      )
      ..cubicTo(
        largo * .68,
        largo * ancho,
        largo * .25,
        largo * ancho * 1.5,
        0,
        0,
      )
      ..close();
    final vena = _trazo(_fondo, math.max(.8, largo * .022));
    canvas
      ..save()
      ..translate(base.dx, base.dy)
      ..rotate(angulo)
      ..drawPath(forma, Paint()..color = _tinta.withValues(alpha: .78))
      ..drawLine(Offset(largo * .06, 0), Offset(largo * .86, 0), vena);
    for (var x = .24; x < .72; x += .16) {
      final alto = largo * ancho * .72;
      canvas
        ..drawLine(Offset(largo * x, 0), Offset(largo * (x + .15), -alto), vena)
        ..drawLine(Offset(largo * x, 0), Offset(largo * (x + .15), alto), vena);
    }
    canvas.restore();
  }

  /// Rama que nace en (0, 0), con hojas alternadas.
  static void _rama(
    Canvas canvas,
    Offset control,
    Offset punta,
    double largo,
    double ancho,
    int hojas,
  ) {
    final tallo = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(control.dx, control.dy, punta.dx, punta.dy);
    canvas.drawPath(tallo, _trazo(_tinta.withValues(alpha: .8), largo * .05));
    final medida = tallo.computeMetrics().first;
    for (var i = 0; i <= hojas; i++) {
      final avance = (i + .8) / (hojas + .8);
      final t = medida.getTangentForOffset(medida.length * avance)!;
      final giro = i == hojas ? 0.0 : (i.isEven ? .85 : -.85);
      _hoja(
        canvas,
        t.position,
        math.atan2(t.vector.dy, t.vector.dx) + giro,
        largo * (1 - avance * .32),
        ancho,
      );
    }
  }

  static void _paisaje(Canvas canvas, double w, double h) {
    final azar = math.Random(5);
    final todo = Rect.fromLTWH(0, 0, w, h);
    canvas
      ..drawRect(todo, Paint()..color = _fondo)
      // Centro apenas más claro y bordes más profundos.
      ..drawRect(
        todo,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset(w * .5, h * .38),
            h * .62,
            const [
              ColoresMarca.veloCampoArriba,
              ColoresMarca.veloCampoMedio,
              ColoresMarca.veloCampoAbajo,
            ],
            const [0, .55, 1],
          ),
      );
    final amplio = _esAmplio(w, h);
    if (amplio) {
      _cielo(canvas, w, h);
      _cordilleraLejana(canvas, w, h);
    }
    _montanas(canvas, w, h, amplio);
    // Grano de papel.
    for (var i = 0; i < 2600; i++) {
      canvas.drawCircle(
        Offset(azar.nextDouble() * w, azar.nextDouble() * h),
        .4 + azar.nextDouble() * .7,
        Paint()
          ..color = azar.nextBool()
              ? ColoresMarca.manchaCampoClara
              : ColoresMarca.manchaCampoOscura,
      );
    }
  }

  /// Cordillera a cada lado: el filo y las sombras con rayas.
  static void _montanas(Canvas canvas, double w, double h, bool amplio) {
    final filo = _trazo(_tinta, 1.8);
    final sombra = _trazo(_tinta.withValues(alpha: .75), 1);
    for (final puntos in [
      // Une las dos cordilleras: sin ella queda un hueco al medio.
      if (amplio)
        [.30, .465, .38, .405, .43, .430, .52, .385, .60, .435, .70, .460],
      [-.05, .425, .09, .365, .15, .385, .22, .355, .33, .41, .42, .445],
      [-.05, .465, .04, .420, .12, .440, .20, .415, .30, .455],
      [.60, .440, .70, .385, .75, .400, .86, .325, .93, .370, 1.05, .340],
      [.72, .455, .82, .405, .90, .425, .97, .395, 1.05, .430],
    ]) {
      final linea = [
        for (var i = 0; i < puntos.length; i += 2)
          Offset(w * puntos[i], h * puntos[i + 1]),
      ];
      final base = h * .47;
      final relleno = Path()..addPolygon(linea, false);
      canvas.drawPath(
        Path.from(relleno)
          ..lineTo(linea.last.dx, base)
          ..lineTo(linea.first.dx, base)
          ..close(),
        Paint()..color = _fondo.withValues(alpha: .85),
      );
      canvas.drawPath(relleno, filo);
      for (var i = 0; i < linea.length - 1; i++) {
        final de = linea[i];
        final a = linea[i + 1];
        // Solo las laderas que bajan van sombreadas.
        if (a.dy <= de.dy) continue;
        for (var p = .06; p < 1; p += .09) {
          final inicio = Offset.lerp(de, a, p)!;
          final largo = 10 + 26 * math.sin(math.pi * p);
          canvas.drawLine(
            inicio + const Offset(0, 2),
            inicio + Offset(-largo * .34, largo),
            sombra,
          );
        }
      }
      // Brillo en las cumbres.
      for (var i = 1; i < linea.length - 1; i++) {
        final c = linea[i];
        if (c.dy < linea[i - 1].dy && c.dy < linea[i + 1].dy) {
          canvas.drawPath(
            Path()
              ..moveTo(c.dx - 13, c.dy + 12)
              ..lineTo(c.dx - 6, c.dy + 9)
              ..lineTo(c.dx - 2, c.dy + 15)
              ..lineTo(c.dx + 4, c.dy + 9)
              ..lineTo(c.dx + 12, c.dy + 13),
            _trazo(_luz, 1.3),
          );
        }
      }
    }
  }

  /// El cielo de la computadora: nubes y aves.
  static void _cielo(Canvas canvas, double w, double h) {
    final nube = _trazo(ColoresMarca.crema.withValues(alpha: .16), 1.4);
    for (final (x, y, ancho) in const [
      (.25, .13, 130.0),
      (.74, .11, 110.0),
      (.13, .27, 100.0),
      (.84, .25, 150.0),
      (.33, .31, 70.0),
      (.67, .33, 80.0),
    ]) {
      final a = ancho / 100;
      canvas
        ..save()
        ..translate(w * x - ancho / 2, h * y)
        ..scale(a)
        ..drawPath(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(4, -16, 24, -12)
            ..quadraticBezierTo(34, -32, 56, -23)
            ..quadraticBezierTo(76, -30, 80, -11)
            ..quadraticBezierTo(98, -12, 100, 0)
            ..close(),
          nube,
        )
        ..drawLine(const Offset(12, 7), const Offset(72, 7), nube)
        ..drawLine(const Offset(34, 13), const Offset(94, 13), nube)
        ..restore();
    }

    final ave = _trazo(ColoresMarca.crema.withValues(alpha: .45), 1.5);
    for (final (x, y, r) in const [
      (.300, .200, 9.0),
      (.322, .180, 7.0),
      (.337, .212, 6.0),
      (.680, .230, 8.0),
      (.702, .250, 6.0),
      (.718, .214, 5.0),
      (.180, .170, 6.0),
    ]) {
      final p = Offset(w * x, h * y);
      canvas.drawPath(
        Path()
          ..moveTo(p.dx - r, p.dy)
          ..quadraticBezierTo(p.dx - r * .4, p.dy - r * .7, p.dx, p.dy)
          ..quadraticBezierTo(p.dx + r * .4, p.dy - r * .7, p.dx + r, p.dy),
        ave,
      );
    }
  }

  /// Montañas del fondo, de lado a lado y apenas marcadas.
  static void _cordilleraLejana(Canvas canvas, double w, double h) {
    for (final (puntos, tono) in const [
      (
        [
          -.05, .340, .07, .290, .17, .345, .27, .275, .37, .350, .46, .305,
          .55, .355, .66, .280, .76, .335, .88, .255, .96, .305, 1.05, .270, //
        ],
        .20,
      ),
      (
        [
          -.05, .395, .10, .345, .22, .400, .34, .355, .47, .405, .58, .350,
          .70, .400, .81, .345, .92, .385, 1.05, .340, //
        ],
        .30,
      ),
    ]) {
      final linea = [
        for (var i = 0; i < puntos.length; i += 2)
          Offset(w * puntos[i], h * puntos[i + 1]),
      ];
      final filo = Path()..addPolygon(linea, false);
      canvas
        ..drawPath(
          Path.from(filo)
            ..lineTo(linea.last.dx, h * .50)
            ..lineTo(linea.first.dx, h * .50)
            ..close(),
          Paint()..color = _luz.withValues(alpha: tono),
        )
        ..drawPath(filo, _trazo(_luz.withValues(alpha: .8), 1.4));
    }
  }

  /// Una colina sembrada, con su filo iluminado y surcos que siguen la forma
  /// del terreno.
  static void _colina(
    Canvas canvas,
    double w,
    double h,
    _Colina datos,
    math.Random azar,
  ) {
    final p = datos.filo;
    final paso = datos.paso;
    Path filo([double baja = 0, double abre = 0]) => Path()
      ..moveTo(w * p[0], h * p[1] + baja)
      ..cubicTo(
        w * p[2],
        h * p[3] + baja - abre,
        w * p[4],
        h * p[5] + baja + abre,
        w * p[6],
        h * p[7] + baja,
      );
    final colina = filo()
      ..lineTo(w * p[6], h + margen * 2)
      ..lineTo(w * p[0], h + margen * 2)
      ..close();
    canvas
      ..drawPath(colina, Paint()..color = Color(datos.color))
      ..save()
      ..clipPath(colina);
    // Los surcos se separan más mientras más abajo están.
    var baja = paso;
    for (var i = 0; i < 12; i++) {
      final surco = filo(baja, i * 2.2);
      // Cada surco: la zanja oscura y a su lado la tierra iluminada.
      canvas
        ..drawPath(surco, _trazo(_tinta.withValues(alpha: .8), 2.2))
        ..drawPath(
          filo(baja - 2.6, i * 2.2),
          _trazo(_luz.withValues(alpha: .55), 1.2),
        );
      // Plantas sembradas sobre cada surco.
      final medida = surco.computeMetrics().first;
      for (var d = azar.nextDouble() * 6; d < medida.length; d += 11 + i * .9) {
        final pie = medida.getTangentForOffset(d)!.position;
        final alto = 2.5 + i * .4 + azar.nextDouble() * 2;
        final hojas = _trazo(
          (i.isEven ? _luz : _tinta).withValues(alpha: .6),
          1,
        );
        canvas
          ..drawLine(pie, pie + Offset(-alto * .5, -alto), hojas)
          ..drawLine(pie, pie + Offset(alto * .5, -alto), hojas);
      }
      baja += paso + i * 1.4;
    }
    canvas
      ..restore()
      ..drawPath(filo(), _trazo(ColoresMarca.filoCampo, 2.6));
  }

  /// Arboledas hechas de trazos cortos.
  static void _arboles(
    Canvas canvas,
    double w,
    double h,
    List<(double, double, double)> arboles,
    math.Random azar,
  ) {
    for (final (x, y, r) in arboles) {
      final centro = Offset(w * x, h * y);
      canvas.drawCircle(
        centro,
        r * .85,
        Paint()..color = _tinta.withValues(alpha: .55),
      );
      for (var i = 0; i < r * 6; i++) {
        final angulo = azar.nextDouble() * math.pi * 2;
        final lejos = math.sqrt(azar.nextDouble()) * r;
        final punto =
            centro + Offset(math.cos(angulo), math.sin(angulo) * .8) * lejos;
        canvas.drawArc(
          Rect.fromCircle(center: punto, radius: 2.4),
          math.pi,
          math.pi,
          false,
          _trazo(i % 5 == 0 ? _luz : _tinta, 1.1),
        );
      }
      canvas.drawLine(
        centro + Offset(0, r * .6),
        centro + Offset(0, r * 1.15),
        _trazo(_tinta, 2),
      );
    }
  }

  void dispose() {
    paisaje.dispose();
    neblina.dispose();
    for (final (_, _, imagen) in plantas) {
      imagen.dispose();
    }
    for (final (_, imagen) in colinas) {
      imagen.dispose();
    }
    for (final (_, dibujo) in ramas) {
      dibujo.dispose();
    }
  }
}

class _PintorPaisaje extends CustomPainter {
  const _PintorPaisaje(this.escena);

  final _Escena escena;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
    escena.paisaje,
    Offset.zero & (size * escena.densidad),
    Offset.zero & size,
    Paint()..filterQuality = FilterQuality.low,
  );

  @override
  bool shouldRepaint(_PintorPaisaje anterior) => anterior.escena != escena;
}

class _PintorViento extends CustomPainter {
  _PintorViento(this.escena, this.vaiven) : super(repaint: vaiven);

  final _Escena escena;
  final ValueListenable<double> vaiven;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = vaiven.value;
    // Va y viene entre -1 y 1. [veces] debe ser entero para que no salte.
    double onda(double desfase, int veces) =>
        math.sin(2 * math.pi * (t * veces + desfase));

    // Neblina que cruza por detrás de las colinas.
    for (final (inicio, alto, escala) in const [
      (0.10, .385, 1.0),
      (0.48, .425, 1.4),
      (0.80, .355, .8),
    ]) {
      final x = ((t * 2 + inicio) % 1) * (w + 300 * escala) - 250 * escala;
      canvas
        ..save()
        ..translate(x, h * alto)
        ..scale(escala)
        ..drawPicture(escena.neblina)
        ..restore();
    }

    // Las colinas ondulan: cada una a su ritmo y las cercanas se mueven más.
    final imagen = Paint()..filterQuality = FilterQuality.low;
    for (var i = 0; i < escena.colinas.length; i++) {
      final (zona, foto) = escena.colinas[i];
      final lado = i.isEven ? 1.0 : -1.0;
      final paso = Offset(
        lado * (6 + i * 2.6) * onda(i * .17, 5),
        (3 + i * 1.2) * onda(i * .29 + .25, 7),
      );
      canvas.drawImageRect(
        foto,
        Offset.zero & (zona.size * escena.densidad),
        zona.shift(paso),
        imagen,
      );
    }

    // El viento mece cada rama a su tiempo. El número de vaivenes es entero
    // para que no salte al repetirse.
    for (var i = 0; i < escena.ramas.length; i++) {
      final (nace, dibujo) = escena.ramas[i];
      final giro =
          math.sin(2 * math.pi * (t * 7 + i * .23)) * .030 +
          math.sin(2 * math.pi * (t * 13 + i * .41)) * .008;
      canvas
        ..save()
        ..translate(nace.dx, nace.dy)
        ..rotate(giro)
        ..drawPicture(dibujo)
        ..restore();
    }

    // Los montes se mecen desde la raíz, con una ráfaga que avanza.
    for (var i = 0; i < escena.plantas.length; i++) {
      final (nace, zona, foto) = escena.plantas[i];
      canvas
        ..save()
        ..translate(nace.dx, nace.dy)
        ..rotate(onda(-i * .085, 9) * .035 + onda(i * .31, 15) * .012)
        ..drawImageRect(
          foto,
          Offset.zero & (zona.size * escena.densidad),
          zona,
          imagen,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_PintorViento anterior) =>
      anterior.escena != escena || anterior.vaiven != vaiven;
}
