import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// La mascota repartidora de Surca: un personaje propio, en 3D estilo arcilla.
/// Saluda con la mano y ladea un poco la cabeza; el resto se queda quieto.
///
/// El modelo y su esqueleto se dibujan con `herramientas/mascota.py`, que deja
/// la animación y una imagen quieta en `assets/images/`.
class IlustracionRepartidor extends StatelessWidget {
  const IlustracionRepartidor({super.key});

  /// Las pruebas lo dejan quieto: un movimiento sin fin no dejaría terminar a
  /// `pumpAndSettle`.
  static bool animar = true;

  static const saluda = AssetImage('assets/images/mascota_saluda.webp');
  static const quieta = AssetImage('assets/images/mascota_quieta.webp');

  @override
  Widget build(BuildContext context) {
    final movimiento = animar && !MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: FittedBox(
          child: SizedBox(
            width: 600,
            height: 660,
            child: CustomPaint(
              painter: const _PintorFondo(),
              child: Image(
                image: movimiento ? saluda : quieta,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El fondo redondo y la sombra en el piso. El verde es medio para que la
/// mascota resalte.
class _PintorFondo extends CustomPainter {
  const _PintorFondo();

  @override
  void paint(Canvas canvas, Size size) {
    const centro = Offset(300, 360);
    canvas.drawCircle(
      centro,
      270,
      Paint()
        ..shader = ui.Gradient.radial(
          centro + const Offset(-70, -110),
          420,
          const [Color(0xFFC9D9AE), Color(0xFF86A372)],
        ),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(303, 622), width: 290, height: 32),
      Paint()
        ..color = const Color(0x45203824)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
  }

  @override
  bool shouldRepaint(_PintorFondo anterior) => false;
}
