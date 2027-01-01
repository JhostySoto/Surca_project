import 'package:flutter/material.dart';

import '../data/servicio_cuentas.dart';
import '../l10n/traductor.dart';
import '../screens/login_screen.dart';
import 'aviso_flotante.dart';
import 'boton_salir.dart';
import 'logo_en_circulo.dart';
import 'repartidor/colores_registro.dart';

/// Marco de las pantallas de espera (activar el correo y datos en revisión):
/// barra arriba y una tarjeta al centro sobre un fondo de curvas de terreno.
class PantallaEspera extends StatelessWidget {
  const PantallaEspera({super.key, required this.hijos});

  final List<Widget> hijos;

  /// Cierra la sesión y lleva al ingreso, para entrar con otra cuenta.
  void _volver(BuildContext context) {
    ServicioCuentas.instancia.cerrarSesion();
    Navigator.of(context)
        .pushNamedAndRemoveUntil(LoginScreen.ruta, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    const enBarra = ButtonStyle(
      foregroundColor: WidgetStatePropertyAll(ColoresRegistro.verde),
    );
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F2),
      body: CustomPaint(
        painter: const _CurvasDeTerreno(),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                // En pantallas angostas el texto baja de línea en vez de salirse.
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: TextButton.icon(
                        style: enBarra,
                        onPressed: () => _volver(context),
                        icon: const Icon(Icons.arrow_back_rounded, size: 20),
                        label: Text('Volver'.tr),
                      ),
                    ),
                    Flexible(
                      child: TextButton.icon(
                        style: enBarra,
                        onPressed: () => salirDeLaCuenta(context),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.logout_rounded, size: 20),
                        label: Text('Cerrar sesión'.tr),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 472),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(26, 26, 26, 22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: ColoresRegistro.borde),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x14000000),
                              blurRadius: 24,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(child: LogoEnCirculo(diametro: 62)),
                            const SizedBox(height: 8),
                            const Text(
                              'Surca',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'NotoSerif',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: ColoresRegistro.verde,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ...hijos,
                            const SizedBox(height: 18),
                            const Divider(
                              height: 1,
                              color: ColoresRegistro.borde,
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '¿Necesitas ayuda?'.tr,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: ColoresRegistro.suave,
                                  ),
                                ),
                                TextButton(
                                  style: enBarra,
                                  onPressed: () => mostrarAvisoFlotante(
                                    context,
                                    'Soporte simulado: todavía no se envía a nadie.'
                                        .tr,
                                  ),
                                  child: Text(
                                    'Contactar a soporte'.tr,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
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

/// El dibujo al centro de la tarjeta: un sobre con una hoja o una lista con un
/// reloj de arena.
class DibujoEspera extends StatelessWidget {
  const DibujoEspera.correo({super.key}) : _revision = false;
  const DibujoEspera.revision({super.key}) : _revision = true;

  final bool _revision;

  @override
  Widget build(BuildContext context) => Center(
    child: CustomPaint(
      size: Size.square(_revision ? 120 : 62),
      painter: _revision ? const _Lista() : const _Sobre(),
    ),
  );
}

const _hoja = Color(0xFF6E9B5C);
const _linea = Color(0xFF6F8D6A);
const _papel = Color(0xFFF1EDDF);
const _arena = Color(0xFFD9BC82);

Paint _relleno(Color color) => Paint()..color = color;

Paint _trazo(Color color, double ancho) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Una hoja que nace en [base] y apunta a [punta].
void _dibujarHoja(Canvas lienzo, Offset base, Offset punta) {
  final medio = (base + punta) / 2;
  final lado = Offset(-(punta - base).dy, (punta - base).dx) * 0.38;
  lienzo.drawPath(
    Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        medio.dx + lado.dx,
        medio.dy + lado.dy,
        punta.dx,
        punta.dy,
      )
      ..quadraticBezierTo(
        medio.dx - lado.dx,
        medio.dy - lado.dy,
        base.dx,
        base.dy,
      ),
    _relleno(_hoja),
  );
}

class _Sobre extends CustomPainter {
  const _Sobre();

  @override
  void paint(Canvas lienzo, Size medida) {
    lienzo.scale(medida.width / 100);
    final solapa = Path()
      ..moveTo(8, 44)
      ..lineTo(50, 12)
      ..lineTo(92, 44);
    lienzo.drawPath(solapa, _relleno(_papel));
    lienzo.drawPath(solapa, _trazo(_linea, 3));
    final carta = RRect.fromLTRBR(22, 24, 78, 72, const Radius.circular(4));
    lienzo.drawRRect(carta, _relleno(Colors.white));
    lienzo.drawRRect(carta, _trazo(_linea, 3));
    for (final y in [36.0, 45.0, 54.0]) {
      lienzo.drawLine(Offset(32, y), Offset(60, y), _trazo(_linea, 2.5));
    }
    final frente = Path()
      ..moveTo(8, 44)
      ..lineTo(50, 70)
      ..lineTo(92, 44)
      ..lineTo(92, 88)
      ..lineTo(8, 88)
      ..close();
    lienzo.drawPath(frente, _relleno(_papel));
    lienzo.drawPath(frente, _trazo(_linea, 3));
    _dibujarHoja(lienzo, const Offset(64, 34), const Offset(97, 4));
  }

  @override
  bool shouldRepaint(_Sobre anterior) => false;
}

class _Lista extends CustomPainter {
  const _Lista();

  @override
  void paint(Canvas lienzo, Size medida) {
    lienzo.scale(medida.width / 120);
    lienzo.drawCircle(const Offset(60, 60), 60, _relleno(_papel));
    final tabla = RRect.fromLTRBR(24, 25, 80, 98, const Radius.circular(6));
    lienzo.drawRRect(tabla, _relleno(Colors.white));
    lienzo.drawRRect(tabla, _trazo(_linea, 3));
    final pinza = RRect.fromLTRBR(40, 19, 64, 31, const Radius.circular(3));
    lienzo.drawRRect(pinza, _relleno(_papel));
    lienzo.drawRRect(pinza, _trazo(_linea, 2.5));
    lienzo.drawRect(
      const Rect.fromLTWH(32, 40, 10, 11),
      _relleno(const Color(0xFFDCD8C8)),
    );
    for (final (y, hasta) in [(42.0, 70.0), (49.0, 66.0), (60.0, 62.0)]) {
      final desde = y < 55 ? 47.0 : 32.0;
      lienzo.drawLine(
        Offset(desde, y),
        Offset(hasta, y),
        _trazo(const Color(0xFFC9C5B3), 2.5),
      );
    }
    lienzo.drawCircle(const Offset(54, 78), 6, _relleno(_linea));
    lienzo.drawPath(
      Path()
        ..moveTo(51, 78)
        ..lineTo(53.5, 80.5)
        ..lineTo(57.5, 75.5),
      _trazo(Colors.white, 1.8),
    );
    _dibujarHoja(lienzo, const Offset(83, 50), const Offset(101, 34));
    _dibujarHoja(lienzo, const Offset(83, 50), const Offset(90, 30));
    // Reloj de arena.
    final vidrio = Path()
      ..moveTo(68, 60)
      ..lineTo(92, 60)
      ..quadraticBezierTo(92, 72, 82, 79)
      ..quadraticBezierTo(92, 86, 92, 98)
      ..lineTo(68, 98)
      ..quadraticBezierTo(68, 86, 78, 79)
      ..quadraticBezierTo(68, 72, 68, 60)
      ..close();
    lienzo.drawPath(vidrio, _relleno(Colors.white));
    lienzo.drawPath(
      Path()
        ..moveTo(71, 96)
        ..quadraticBezierTo(80, 82, 89, 96)
        ..close(),
      _relleno(_arena),
    );
    lienzo.drawPath(
      Path()
        ..moveTo(73, 70)
        ..lineTo(87, 70)
        ..lineTo(80, 77)
        ..close(),
      _relleno(_arena),
    );
    lienzo.drawPath(vidrio, _trazo(_linea, 2.5));
    for (final y in [60.0, 98.0]) {
      lienzo.drawLine(Offset(64, y), Offset(96, y), _trazo(_linea, 4.5));
    }
  }

  @override
  bool shouldRepaint(_Lista anterior) => false;
}

/// Líneas como las de un mapa de relieve en dos esquinas.
class _CurvasDeTerreno extends CustomPainter {
  const _CurvasDeTerreno();

  @override
  void paint(Canvas lienzo, Size medida) {
    final trazo = _trazo(const Color(0x33A99A6B), 1.2);
    lienzo.save();
    lienzo.clipRect(Offset.zero & medida);
    for (final invertida in [false, true]) {
      lienzo.save();
      if (invertida) {
        lienzo.translate(medida.width, medida.height);
        lienzo.scale(-1);
      }
      // Dibujada para la esquina de arriba a la derecha.
      for (var n = 0; n < 9; n++) {
        final d = n * 24.0;
        final x = medida.width - 300 + d;
        lienzo.drawPath(
          Path()
            ..moveTo(x, 0)
            ..cubicTo(
              x - 10,
              130 - d * 0.5,
              x + 120,
              150 - d * 0.4,
              x + 150,
              215 - d * 0.7,
            )
            ..cubicTo(
              x + 185,
              285 - d * 0.8,
              x + 250,
              235 - d * 0.6,
              medida.width + 20,
              280 - d * 0.9,
            ),
          trazo,
        );
      }
      lienzo.restore();
    }
    lienzo.restore();
  }

  @override
  bool shouldRepaint(_CurvasDeTerreno anterior) => false;
}
