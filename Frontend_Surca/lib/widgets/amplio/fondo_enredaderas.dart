import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'paisaje_acceso.dart';

/// El fondo alrededor de la tarjeta del ingreso: enredaderas que cuelgan desde
/// arriba y trepan desde abajo. A los lados, donde sobra espacio, bajan y suben
/// más.
///
/// Brotan al entrar: los tallos avanzan y las hojas se abren detrás. Todo se
/// dibuja aquí, sin imágenes. Cada forma de hoja se prepara una sola vez y
/// mientras crece solo se estampa; al terminar, el fondo queda guardado entero.
class FondoEnredaderas extends StatefulWidget {
  const FondoEnredaderas({
    super.key,
    required this.oscuro,
    required this.color,
    this.brote = 0,
    this.compacto = false,
  });

  final bool oscuro;

  /// El color liso de detrás.
  final Color color;

  /// Cada vez que cambia, las plantas vuelven a nacer.
  final int brote;

  /// Para el teléfono: el mismo dibujo, con hojas más pequeñas y las ramas
  /// largas pegadas a los bordes para no tapar el formulario.
  final bool compacto;

  static const duracion = Duration(milliseconds: 1800);

  /// Dibujos del crecimiento: unos 30 por segundo bastan y cuestan la mitad.
  static const pasos = 54;

  /// Brotan una sola vez mientras la app está abierta.
  static bool yaBrotaron = false;

  @override
  State<FondoEnredaderas> createState() => _FondoEnredaderasState();
}

class _FondoEnredaderasState extends State<FondoEnredaderas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _crece = AnimationController(
    vsync: this,
    duration: FondoEnredaderas.duracion,
  );

  /// El crecimiento a saltos: solo se redibuja cuando cambia de paso.
  late final _paso = ValueNotifier<double>(0);

  /// La pantalla que entra, mientras todavía se está mostrando.
  Animation<double>? _entrando;

  /// Se siembra cuando la pantalla terminó de entrar, para no frenar el cambio.
  bool _listo = false;

  _Planta? _planta;
  (Size, double, bool, bool)? _hecha;
  bool? _conMovimiento;

  @override
  void initState() {
    super.initState();
    _crece.addListener(
      () => _paso.value =
          (_crece.value * FondoEnredaderas.pasos).round() /
          FondoEnredaderas.pasos,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final mover =
        PaisajeAcceso.animar && !MediaQuery.disableAnimationsOf(context);
    if (mover == _conMovimiento) return;
    _conMovimiento = mover;
    final entrada = ModalRoute.of(context)?.animation;
    if (mover && !_listo && entrada != null && !entrada.isCompleted) {
      _entrando = entrada..addStatusListener(_alEntrar);
      return;
    }
    _listo = true;
    _primerBrote();
  }

  void _primerBrote() {
    if (FondoEnredaderas.yaBrotaron) {
      _crece.value = 1;
      return;
    }
    if (_conMovimiento ?? false) FondoEnredaderas.yaBrotaron = true;
    _nacer();
  }

  void _alEntrar(AnimationStatus estado) {
    if (estado != AnimationStatus.completed) return;
    _entrando?.removeStatusListener(_alEntrar);
    _entrando = null;
    setState(() => _listo = true);
    _primerBrote();
  }

  @override
  void didUpdateWidget(FondoEnredaderas anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.brote != widget.brote) _nacer();
  }

  void _nacer() {
    if (!_listo) return;
    if (_conMovimiento ?? false) {
      _crece.forward(from: 0);
    } else {
      _crece.value = 1;
    }
  }

  _Planta _sembrar(Size medida, double densidad) {
    final pedida = (medida, densidad, widget.oscuro, widget.compacto);
    final guardada = _planta;
    if (guardada != null && _hecha == pedida) return guardada;
    guardada?.dispose();
    _hecha = pedida;
    return _planta = _Enredaderas(
      widget.oscuro,
      compacto: widget.compacto,
    ).sembrar(medida, densidad);
  }

  @override
  void dispose() {
    _entrando?.removeStatusListener(_alEntrar);
    _planta?.dispose();
    _crece.dispose();
    _paso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: !_listo
          ? ColoredBox(color: widget.color, child: const SizedBox.expand())
          : LayoutBuilder(
              builder: (context, medidas) => CustomPaint(
                size: medidas.biggest,
                painter: _PintorPlanta(
                  _sembrar(
                    medidas.biggest,
                    MediaQuery.devicePixelRatioOf(context),
                  ),
                  _paso,
                  widget.color,
                ),
              ),
            ),
    ),
  );
}

class _PintorPlanta extends CustomPainter {
  _PintorPlanta(this.planta, this.crece, this.color) : super(repaint: crece);

  final _Planta planta;
  final ValueNotifier<double> crece;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    planta.pintar(canvas, size, crece.value);
  }

  @override
  bool shouldRepaint(_PintorPlanta anterior) =>
      anterior.planta != planta || anterior.color != color;
}

/// Las dos capas de plantas de una ventana: la pálida de atrás y la viva.
class _Planta {
  _Planta(this.densidad);

  final double densidad;
  final capas = [_Capa(), _Capa()];

  /// Una hoja de cada color, ya dibujada, una al lado de la otra.
  ui.Image? _muestras;
  final _celdas = <Color, Rect>{};

  /// El fondo ya crecido del todo.
  ui.Image? _entera;

  static const _tamano = 48.0;
  static const _celda = Size(82, 66);
  static const _raiz = Offset(3, 33);

  ui.Image _preparar() {
    final lista = _muestras;
    if (lista != null) return lista;
    final grabadora = ui.PictureRecorder();
    final lienzo = Canvas(grabadora)..scale(densidad);
    for (final capa in capas) {
      for (final hoja in capa.hojas) {
        if (_celdas.containsKey(hoja.color)) continue;
        final x = _celdas.length * _celda.width;
        _celdas[hoja.color] = Rect.fromLTWH(
          x * densidad,
          0,
          _celda.width * densidad,
          _celda.height * densidad,
        );
        _dibujarHoja(
          lienzo,
          Offset(x, 0) + _raiz,
          _tamano,
          hoja.color,
          hoja.vena,
        );
      }
    }
    final dibujo = grabadora.endRecording();
    final imagen = dibujo.toImageSync(
      math.max(1, (_celdas.length * _celda.width * densidad).ceil()),
      math.max(1, (_celda.height * densidad).ceil()),
    );
    dibujo.dispose();
    return _muestras = imagen;
  }

  /// Todo lo que ya brotó en el momento [t].
  void _crecido(Canvas canvas, double t) {
    final muestras = _preparar();
    final suave = Paint()..filterQuality = FilterQuality.medium;
    for (final capa in capas) {
      for (final tallo in capa.tallos) {
        if (t <= tallo.nace) continue;
        final avance = math.min(1.0, (t - tallo.nace) / tallo.dura);
        if (avance == 1) {
          canvas.drawPath(tallo.camino, tallo.trazo);
          continue;
        }
        for (final tramo in tallo.tramos) {
          canvas.drawPath(
            tramo.extractPath(0, tramo.length * avance),
            tallo.trazo,
          );
        }
      }

      final lugares = <RSTransform>[];
      final recortes = <Rect>[];
      for (final hoja in capa.hojas) {
        // Van en orden de nacimiento: de aquí en adelante no hay ninguna.
        if (hoja.nace >= t) break;
        final abre = math.min(1.0, (t - hoja.nace) / _Hoja.dura);
        final escala = abre == 1 ? 1.0 : Curves.easeOutBack.transform(abre);
        lugares.add(
          RSTransform.fromComponents(
            rotation: hoja.angulo,
            scale: hoja.s * escala / (_tamano * densidad),
            anchorX: _raiz.dx * densidad,
            anchorY: _raiz.dy * densidad,
            translateX: hoja.nudo.dx,
            translateY: hoja.nudo.dy,
          ),
        );
        recortes.add(_celdas[hoja.color]!);
      }
      if (lugares.isNotEmpty) {
        canvas.drawAtlas(muestras, lugares, recortes, null, null, null, suave);
      }
    }
  }

  void pintar(Canvas canvas, Size size, double t) {
    if (t < 1) {
      _crecido(canvas, t);
      return;
    }
    var entera = _entera;
    if (entera == null) {
      final grabadora = ui.PictureRecorder();
      _crecido(Canvas(grabadora)..scale(densidad), 1);
      final dibujo = grabadora.endRecording();
      entera = _entera = dibujo.toImageSync(
        math.max(1, (size.width * densidad).round()),
        math.max(1, (size.height * densidad).round()),
      );
      dibujo.dispose();
    }
    canvas.drawImageRect(
      entera,
      Offset.zero & Size(entera.width.toDouble(), entera.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  void dispose() {
    _muestras?.dispose();
    _entera?.dispose();
  }
}

/// Un tallo o un zarcillo, que avanza de la raíz a la punta.
class _Tallo {
  _Tallo(this.camino, this.trazo, this.nace, this.dura)
    : tramos = camino.computeMetrics().toList();

  final Path camino;
  final Paint trazo;
  final double nace;
  final double dura;
  final List<ui.PathMetric> tramos;
}

/// Una hoja, que se abre desde su nudo.
class _Hoja {
  _Hoja(this.nudo, this.angulo, this.s, this.color, this.vena, this.nace);

  final Offset nudo;
  final double angulo;
  final double s;
  final Color color;
  final Color vena;
  final double nace;

  static const dura = .14;
}

class _Capa {
  final tallos = <_Tallo>[];
  final hojas = <_Hoja>[];
}

/// Hoja en forma de corazón con punta, con su cabito y sus nervios.
void _dibujarHoja(
  Canvas canvas,
  Offset nudo,
  double s,
  Color color,
  Color vena,
) {
  canvas
    ..save()
    ..translate(nudo.dx, nudo.dy);
  final hoja = Path()
    ..moveTo(s * .22, 0)
    ..cubicTo(s * .02, -s * .62, s * .80, -s * .78, s * 1.05, -s * .34)
    ..quadraticBezierTo(s * 1.28, -s * .12, s * 1.55, 0)
    ..quadraticBezierTo(s * 1.28, s * .12, s * 1.05, s * .34)
    ..cubicTo(s * .80, s * .78, s * .02, s * .62, s * .22, 0)
    ..close();
  final trazo = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = math.max(.8, s * .06)
    ..color = vena;
  canvas
    ..drawLine(
      Offset.zero,
      Offset(s * .25, 0),
      Paint()
        ..strokeWidth = math.max(1, s * .08)
        ..color = color,
    )
    ..drawPath(hoja, Paint()..color = color)
    ..drawLine(Offset(s * .28, 0), Offset(s * 1.22, 0), trazo);
  for (final x in const [.52, .80]) {
    canvas
      ..drawLine(Offset(s * x, 0), Offset(s * (x + .22), -s * .27), trazo)
      ..drawLine(Offset(s * x, 0), Offset(s * (x + .22), s * .27), trazo);
  }
  canvas.restore();
}

class _Enredaderas {
  _Enredaderas(this.oscuro, {this.compacto = false});

  final bool oscuro;
  final bool compacto;

  /// Siempre la misma planta: el azar parte de la misma semilla.
  final _azar = math.Random(21);

  Color _tono(int claro, int noche) => Color(oscuro ? noche : claro);

  late final _fondo = (
    tallo: _tono(0xFFA9BD93, 0xFF27351F),
    hojas: [
      _tono(0xFFC3D5AC, 0xFF1F2E1B),
      _tono(0xFFB2C998, 0xFF243620),
      _tono(0xFFCEDDB9, 0xFF1B2818),
    ],
    vena: _tono(0xFFDFEACD, 0xFF2E4228),
  );

  late final _frente = (
    tallo: _tono(0xFF5C7A35, 0xFF4A6331),
    hojas: [
      _tono(0xFF3F7032, 0xFF2F5427),
      _tono(0xFF5A8C3C, 0xFF3F6A2F),
      _tono(0xFF77A548, 0xFF50803A),
      _tono(0xFF2F5A2C, 0xFF264720),
    ],
    vena: _tono(0xFFB9D58C, 0xFF7C9F58),
  );

  double _entre(double a, double b) => a + (b - a) * _azar.nextDouble();

  _Planta sembrar(Size size, double densidad) {
    final planta = _Planta(densidad);
    // Primero la capa pálida, que da profundidad, y encima la viva.
    for (final (capa, tonos, paso, escala) in [
      (planta.capas[0], _fondo, 74.0, 1.35),
      (planta.capas[1], _frente, 92.0, 1.0),
    ]) {
      for (final arriba in const [true, false]) {
        if (compacto) {
          // La capa pálida es la primera y va un poco más grande.
          _cascada(capa, size, tonos, paso < 80 ? .82 : .64, arriba: arriba);
        } else {
          _guirnalda(capa, size, tonos, paso, escala, arriba: arriba);
        }
      }
      capa.hojas.sort((a, b) => a.nace.compareTo(b.nace));
    }
    return planta;
  }

  /// La guirnalda del teléfono: ramas cortas a lo ancho y, en cada esquina,
  /// tres que caen (o trepan) más cuanto más cerca están del borde.
  void _cascada(
    _Capa plantas,
    Size size,
    ({Color tallo, List<Color> hojas, Color vena}) capa,
    double escala, {
    required bool arriba,
  }) {
    final w = size.width;
    final h = size.height;
    // Dónde nace cada rama y cuánto mide.
    final ramas = <(double, double)>[
      for (var x = 58.0; x < w - 50; x += _entre(30, 44)) (x, _entre(12, 34)),
      for (final (orilla, largo) in const [
        (6.0, .34),
        (21.0, .22),
        (38.0, .11),
      ])
        for (final x in [orilla, w - orilla])
          (x + _entre(-4, 4), h * largo * _entre(.8, 1.2) * (arriba ? 1 : .75)),
    ];
    for (final (x, largo) in ramas) {
      final vaiven = _entre(6, 13) * (_azar.nextBool() ? 1 : -1);
      final rama = Path()
        ..moveTo(x, 4)
        ..cubicTo(
          x + vaiven,
          4 + largo * .32,
          x - vaiven,
          4 + largo * .68,
          x + vaiven * .5,
          4 + largo,
        );
      _rama(
        plantas,
        arriba ? rama : _espejo(rama, h),
        capa,
        escala,
        grueso: 2.4,
        nace: _entre(.04, .34),
        dura: _entre(.32, .50),
      );
    }

    final tallo = Path()..moveTo(-10, 10);
    for (var x = -10.0; x < w + 10; x += 90) {
      tallo.cubicTo(x + 24, _entre(14, 22), x + 66, _entre(0, 6), x + 90, 10);
    }
    _rama(
      plantas,
      arriba ? tallo : _espejo(tallo, h),
      capa,
      escala * 1.1,
      grueso: 3.6,
      nace: 0,
      dura: .55,
    );
  }

  /// Un tallo a lo largo del borde y las ramas que salen de él.
  void _guirnalda(
    _Capa plantas,
    Size size,
    ({Color tallo, List<Color> hojas, Color vena}) capa,
    double paso,
    double escala, {
    required bool arriba,
  }) {
    final w = size.width;
    final h = size.height;
    // Hasta dónde llega la tarjeta a cada lado del centro.
    final tarjeta = math.min(460.0, w / 2 - 24);

    for (var x = _entre(0, paso * .5); x < w + paso; x += paso) {
      final fuera = (x - w / 2).abs() - tarjeta;
      // Sobre la tarjeta las ramas son cortas; hacia las orillas, largas.
      final largo = fuera < 0
          ? _entre(20, 46) * escala
          : h *
                (.10 +
                    .34 * (fuera / math.max(1, w / 2 - tarjeta)).clamp(0, 1)) *
                _entre(.75, 1.2) *
                (arriba ? 1 : .8);
      final inicio = Offset(x, 4);
      final vaiven = _entre(14, 34) * (_azar.nextBool() ? 1 : -1);
      final rama = Path()
        ..moveTo(inicio.dx, inicio.dy)
        ..cubicTo(
          inicio.dx + vaiven,
          inicio.dy + largo * .32,
          inicio.dx - vaiven,
          inicio.dy + largo * .68,
          inicio.dx + vaiven * .5,
          inicio.dy + largo,
        );
      // Brotan por todas partes: cada rama empieza cuando quiere.
      _rama(
        plantas,
        arriba ? rama : _espejo(rama, h),
        capa,
        escala,
        nace: _entre(.04, .34),
        dura: _entre(.32, .50),
      );
    }

    final tallo = Path()..moveTo(-10, 12);
    for (var x = -10.0; x < w + 10; x += 130) {
      tallo.cubicTo(x + 35, _entre(20, 34), x + 95, _entre(-6, 6), x + 130, 12);
    }
    _rama(
      plantas,
      arriba ? tallo : _espejo(tallo, h),
      capa,
      escala * 1.1,
      grueso: 3.2,
      nace: 0,
      dura: .55,
    );
  }

  /// El mismo camino, para el borde de abajo.
  Path _espejo(Path camino, double alto) => camino.transform(
    Float64List.fromList([1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 0, alto, 0, 1]),
  );

  /// Un tallo con hojas alternadas a los lados y algún zarcillo. Cada hoja
  /// nace cuando el tallo llega a su nudo.
  void _rama(
    _Capa plantas,
    Path rama,
    ({Color tallo, List<Color> hojas, Color vena}) capa,
    double escala, {
    required double nace,
    required double dura,
    double grueso = 2,
  }) {
    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = grueso * escala
      ..color = capa.tallo;
    final tallo = _Tallo(rama, linea, nace, dura);
    plantas.tallos.add(tallo);

    for (final tramo in tallo.tramos) {
      var lado = 1.0;
      for (var d = 10.0; d < tramo.length; d += _entre(16, 23) * escala) {
        final aqui = tramo.getTangentForOffset(d)!;
        final rumbo = math.atan2(aqui.vector.dy, aqui.vector.dx);
        final llega = nace + dura * d / tramo.length;
        // Las hojas de la punta son más pequeñas.
        final punta = 1 - .45 * (d / tramo.length);
        final tamano = _entre(16, 26) * escala * punta;
        plantas.hojas.add(
          _Hoja(
            aqui.position,
            rumbo + lado * _entre(.7, 1.25),
            tamano,
            capa.hojas[_azar.nextInt(capa.hojas.length)],
            capa.vena,
            llega,
          ),
        );
        if (_azar.nextDouble() < .09) {
          _zarcillo(
            plantas,
            aqui.position,
            rumbo - lado * 1.4,
            escala,
            capa.tallo,
            llega,
          );
        }
        lado = -lado;
      }
      final fin = tramo.getTangentForOffset(tramo.length)!;
      plantas.hojas.add(
        _Hoja(
          fin.position,
          math.atan2(fin.vector.dy, fin.vector.dx),
          12 * escala,
          capa.hojas.first,
          capa.vena,
          nace + dura,
        ),
      );
    }
  }

  /// El rulito con el que la planta se agarra.
  void _zarcillo(
    _Capa plantas,
    Offset desde,
    double angulo,
    double escala,
    Color color,
    double nace,
  ) {
    final rulo = Path()..moveTo(desde.dx, desde.dy);
    var punto = desde;
    var rumbo = angulo;
    var paso = 4.2 * escala;
    for (var i = 0; i < 16; i++) {
      punto += Offset(math.cos(rumbo), math.sin(rumbo)) * paso;
      rulo.lineTo(punto.dx, punto.dy);
      rumbo += .12 + i * .045;
      paso *= .93;
    }
    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.1 * escala
      ..color = color;
    plantas.tallos.add(_Tallo(rulo, linea, nace, .14));
  }
}
