import 'package:flutter/material.dart';

import '../../l10n/traductor.dart';
import '../../theme/app_theme.dart';
import '../logo_en_circulo.dart';
import 'colores_registro.dart';
import 'ilustracion_repartidor.dart';

/// La marca arriba: la flecha de volver, el logo y el lema.
class MarcaRegistro extends StatelessWidget {
  const MarcaRegistro({super.key, required this.alVolver});

  final VoidCallback alVolver;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: 'Volver'.tr,
        onPressed: alVolver,
        icon: const Icon(Icons.arrow_back_rounded, color: SurcaFijos.crema),
      ),
      const SizedBox(width: 4),
      // El mismo logo del ingreso y la bienvenida.
      const ExcludeSemantics(child: LogoEnCirculo(diametro: 56)),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Surca',
              style: TextStyle(
                fontSize: 26,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: SurcaFijos.crema,
              ),
            ),
            Text(
              'Del surco a tu mesa, en Loja'.tr,
              style: const TextStyle(fontSize: 12, color: SurcaFijos.crema),
            ),
          ],
        ),
      ),
    ],
  );
}

/// El título bajo la ilustración.
class LemaRegistro extends StatelessWidget {
  const LemaRegistro({super.key, this.tamano = 26});

  final double tamano;

  @override
  Widget build(BuildContext context) => Text(
    'Reparte con Surca'.tr,
    textAlign: TextAlign.center,
    style: TextStyle(
      fontSize: tamano,
      fontWeight: FontWeight.w700,
      color: SurcaFijos.crema,
    ),
  );
}

/// La mitad verde de la tarjeta en pantalla ancha, con el borde curvo.
class PanelMarca extends StatelessWidget {
  const PanelMarca({super.key, required this.alVolver});

  final VoidCallback alVolver;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _PintorCurva(),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 56, 16),
      child: Column(
        children: [
          MarcaRegistro(alVolver: alVolver),
          // La mascota y su título van juntos y centrados; la mascota no llena
          // todo el alto para que el diseño respire.
          Expanded(
            child: LayoutBuilder(
              builder: (context, espacio) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: espacio.maxHeight * .72,
                    child: const IlustracionRepartidor(),
                  ),
                  const SizedBox(height: 14),
                  const LemaRegistro(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}

class _PintorCurva extends CustomPainter {
  const _PintorCurva();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Path curva(double extra) => Path()
      ..moveTo(0, 0)
      ..lineTo(w - 76 + extra, 0)
      ..cubicTo(
        w - 10 + extra,
        h * .2,
        w + 8 + extra,
        h * .45,
        w - 14 + extra,
        h * .64,
      )
      ..cubicTo(
        w - 30 + extra,
        h * .8,
        w - 56 + extra,
        h * .92,
        w - 90 + extra,
        h,
      )
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(curva(16), Paint()..color = ColoresRegistro.amarillo);
    canvas.drawPath(curva(0), Paint()..color = ColoresRegistro.verde);
  }

  @override
  bool shouldRepaint(_PintorCurva anterior) => false;
}
