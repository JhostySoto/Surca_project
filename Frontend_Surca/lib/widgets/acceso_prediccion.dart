import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import '../l10n/traductor.dart';

/// Tarjeta grande que lleva al productor a la predicción de la demanda.
class AccesoPrediccion extends StatelessWidget {
  const AccesoPrediccion({
    super.key,
    required this.alTocar,
    this.amplio = false,
  });

  final VoidCallback alTocar;

  /// En computadora: más alta, con etiqueta y botón con texto.
  final bool amplio;

  @override
  Widget build(BuildContext context) {
    final borde = BorderRadius.circular(22);
    return Material(
      color: ColoresMarca.verdeOscuro,
      borderRadius: borde,
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      shadowColor: ColoresMarca.sombra,
      child: InkWell(
        onTap: alTocar,
        child: CustomPaint(
          painter: const _PintorHojas(),
          child: Container(
            constraints: BoxConstraints(minHeight: amplio ? 230 : 0),
            padding: EdgeInsets.all(amplio ? 24 : 16),
            child: Row(
              children: [
                const CustomPaint(
                  size: Size(84, 84),
                  painter: _PintorGrafico(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (amplio) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: ColoresMarca.verdeSuave,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Función inteligente'.tr,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: ColoresMarca.verdeOscuro,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Text(
                        'Predicción de demanda'.tr,
                        style: const TextStyle(
                          fontSize: 21,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: ColoresMarca.crema,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Mira si te alcanza el producto para vender más'.tr,
                        style: const TextStyle(
                          fontSize: 14,
                          color: ColoresMarca.crema,
                        ),
                      ),
                      SizedBox(height: amplio ? 16 : 8),
                      if (amplio)
                        FilledButton.icon(
                          onPressed: alTocar,
                          style: FilledButton.styleFrom(
                            backgroundColor: ColoresMarca.crema,
                            foregroundColor: ColoresMarca.verdeOscuro,
                          ),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text('Ver predicción'.tr),
                        )
                      else
                        const CircleAvatar(
                          radius: 18,
                          backgroundColor: ColoresMarca.crema,
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: ColoresMarca.verdeOscuro,
                          ),
                        ),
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

/// Barras que crecen con una flecha hacia arriba.
class _PintorGrafico extends CustomPainter {
  const _PintorGrafico();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 84);
    final claras = Paint()..color = ColoresMarca.crema;
    final verdes = Paint()..color = ColoresMarca.verdeSuave;
    const alturas = [18.0, 28.0, 24.0, 40.0];
    for (var i = 0; i < alturas.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(8 + i * 19, 74 - alturas[i], 12, alturas[i]),
          const Radius.circular(2),
        ),
        i < 2 ? claras : verdes,
      );
    }
    canvas.drawRect(const Rect.fromLTWH(2, 76, 80, 3), verdes);
    final trazo = Paint()
      ..color = ColoresMarca.verdeSuave
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(6, 44)
        ..lineTo(30, 24)
        ..lineTo(44, 32)
        ..lineTo(72, 8)
        ..moveTo(56, 7)
        ..lineTo(73, 7)
        ..lineTo(73, 24),
      trazo,
    );
  }

  @override
  bool shouldRepaint(_PintorGrafico anterior) => false;
}

/// Hojas tenues en las esquinas de la tarjeta.
class _PintorHojas extends CustomPainter {
  const _PintorHojas();

  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()..color = ColoresMarca.hojasTenues;
    void hoja(Offset base, double giro, double largo) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(giro);
      canvas.drawPath(
        Path()
          ..quadraticBezierTo(largo * 0.5, -largo * 0.42, largo, 0)
          ..quadraticBezierTo(largo * 0.5, largo * 0.42, 0, 0)
          ..close(),
        pintura,
      );
      canvas.restore();
    }

    hoja(Offset(-6, size.height * 0.35), -0.9, 70);
    hoja(Offset(10, size.height * 0.2), -0.2, 56);
    hoja(Offset(size.width - 62, size.height + 6), -0.6, 76);
    hoja(Offset(size.width - 20, size.height * 0.7), -1.4, 56);
  }

  @override
  bool shouldRepaint(_PintorHojas anterior) => false;
}
