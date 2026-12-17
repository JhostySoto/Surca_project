import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import 'adornos_bienvenida.dart';
import 'estilo_acceso.dart';
import 'logo_en_circulo.dart';
import '../l10n/textos.dart';

/// Parte de arriba del ingreso: título, frase y el logo sobre un paisaje de
/// campo.
class CabeceraAcceso extends StatelessWidget {
  const CabeceraAcceso({
    super.key,
    required this.avance,
    required this.registro,
    this.conVolver = false,
  });

  /// 0 es iniciar sesión y 1 es crear cuenta.
  final Animation<double> avance;
  final bool registro;

  /// Solo cuando hay a dónde regresar: quien explora sin cuenta.
  final bool conVolver;

  @override
  Widget build(BuildContext context) {
    final arriba = MediaQuery.paddingOf(context).top;
    if (!conVolver) return _contenido(arriba);
    // La flecha va sobre toda la cabecera para que siempre se pueda tocar.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _contenido(arriba),
        Positioned(
          left: 4,
          top: arriba,
          child: const BackButton(color: ColoresMarca.verdeOscuro),
        ),
      ],
    );
  }

  Widget _contenido(double arriba) {
    return Column(
      children: [
        // Se deja libre la zona de la flecha.
        SizedBox(height: arriba + 40),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: TituloAcceso(registro: registro),
        ),
        const SizedBox(height: 8),
        // En el registro el logo se achica para dar espacio.
        AnimatedBuilder(
          animation: avance,
          builder: (context, _) {
            final diametro =
                136 - 44 * Curves.easeInOut.transform(avance.value);
            // El paisaje va en su propia capa: se dibuja una vez y no en cada
            // cuadro de la animación de entrada.
            return SizedBox(
              width: double.infinity,
              height: diametro + 14,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(painter: _PintorPaisaje()),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: LogoEnCirculo(diametro: diametro),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Saludo del ingreso o del registro; al cambiar, uno releva al otro.
class TituloAcceso extends StatelessWidget {
  const TituloAcceso({
    super.key,
    required this.registro,
    this.sencillo = false,
  });

  final bool registro;

  /// Más pequeño y sin hojas, para la tarjeta de computadora.
  final bool sencillo;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 300),
    // El título anterior se va antes de que llegue el nuevo.
    switchInCurve: const Interval(0.4, 1, curve: Curves.easeOut),
    switchOutCurve: const Interval(0.5, 1),
    transitionBuilder: (child, animacion) => FadeTransition(
      opacity: animacion,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(animacion),
        child: child,
      ),
    ),
    child: _Titulo(
      key: ValueKey(registro),
      sencillo: sencillo,
      titulo: registro
          ? context.textos.accesoUnete
          : sencillo
          ? context.textos.saludoProductor
          : context.textos.accesoHolaDeNuevo,
      frase: registro
          ? context.textos.accesoSeParte
          : context.textos.accesoBuenoVerte,
    ),
  );
}

class _Titulo extends StatelessWidget {
  const _Titulo({
    super.key,
    required this.titulo,
    required this.frase,
    required this.sencillo,
  });

  final String titulo;
  final String frase;
  final bool sencillo;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!sencillo) ...const [
              HojaSuelta(
                angulo: 3.9,
                tamano: 22,
                color: ColoresMarca.verdeOscuro,
              ),
              SizedBox(width: 10),
            ],
            Text(
              titulo,
              style: TextStyle(
                fontFamily: 'NotoSerif',
                fontSize: sencillo ? 23 : 30,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: sencillo ? EstiloAcceso.verde : ColoresMarca.verdeOscuro,
              ),
            ),
            if (!sencillo) ...const [
              SizedBox(width: 10),
              HojaSuelta(
                angulo: -0.75,
                tamano: 22,
                color: ColoresMarca.verdeOscuro,
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 2),
      Text(
        frase,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: sencillo ? 14 : 16,
          color: sencillo ? EstiloAcceso.marron : ColoresMarca.marron,
        ),
      ),
    ],
  );
}

/// Montañas de acuarela y sembríos detrás del logo, con ramitas en los bordes.
/// Sobresale por abajo para quedar detrás del interruptor.
class _PintorPaisaje extends CustomPainter {
  const _PintorPaisaje();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final base = h + 34;
    final azar = math.Random(3);

    /// Una cordillera de cerros redondeados: el borde se suaviza entre cima y
    /// cima, el relleno se aclara o se oscurece hacia abajo, y lleva manchas
    /// como de acuarela, un borde difuso y un poco de luz en la cresta.
    void cordillera(List<(double, double)> cimas, Color arriba, Color abajo) {
      // Se achata la altura para que las laderas sean suaves, no filosas.
      final media =
          cimas.fold<double>(0, (suma, c) => suma + c.$2) / cimas.length;
      final puntos = [
        for (final (x, y) in cimas)
          Offset(w * x, h * (media + (y - media) * 0.8)),
      ];
      // Curva que pasa por el punto medio entre cada par de cimas.
      final cresta = Path()..moveTo(-4, puntos.first.dy);
      cresta.lineTo(puntos.first.dx, puntos.first.dy);
      for (var i = 0; i < puntos.length - 1; i++) {
        final medio = Offset(
          (puntos[i].dx + puntos[i + 1].dx) / 2,
          (puntos[i].dy + puntos[i + 1].dy) / 2,
        );
        cresta.quadraticBezierTo(
          puntos[i].dx,
          puntos[i].dy,
          medio.dx,
          medio.dy,
        );
      }
      cresta.lineTo(w + 4, puntos.last.dy);
      final forma = Path.from(cresta)
        ..lineTo(w + 4, base - 14)
        ..lineTo(-4, base - 14)
        ..close();
      canvas
        ..drawPath(
          forma,
          Paint()
            ..shader = ui.Gradient.linear(Offset(0, h * .1), Offset(0, h), [
              arriba,
              abajo,
            ]),
        )
        ..save()
        ..clipPath(forma);
      // Manchas suaves. Son círculos con transparencia, de dos tamaños
      // superpuestos: se ven difusos y cuestan mucho menos que un degradado
      // o un desenfoque por cada mancha.
      for (var i = 0; i < 34; i++) {
        final centro = Offset(azar.nextDouble() * w, azar.nextDouble() * h);
        final radio = 18 + azar.nextDouble() * 40;
        final color = azar.nextBool()
            ? ColoresMarca.neblinaClara
            : ColoresMarca.neblinaVerde;
        canvas.drawCircle(
          centro,
          radio,
          Paint()
            ..shader = ui.Gradient.radial(centro, radio, [
              color,
              color.withValues(alpha: 0),
            ]),
        );
      }
      canvas.restore();
      // Luz sobre la cresta, en tres trazos que se van afinando para que el
      // borde no quede recortado ni necesite desenfoque.
      for (final (ancho, opacidad) in const [
        (9.0, 0.10),
        (5.0, 0.16),
        (2.0, 0.3),
      ]) {
        canvas.drawPath(
          cresta.shift(const Offset(0, 1)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = ancho
            ..color = arriba.withValues(alpha: opacidad),
        );
      }
    }

    /// Neblina entre las capas: una franja clara y difusa.
    void niebla(double y) {
      for (final (ancho, alto, opacidad) in const [
        (1.3, .22, 0.07),
        (1.0, .15, 0.09),
        (0.7, .09, 0.11),
      ]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * .5, h * y),
            width: w * ancho,
            height: h * alto,
          ),
          Paint()..color = const Color(0xFFFFFFF0).withValues(alpha: opacidad),
        );
      }
    }

    // Las lejanas, claras por la neblina.
    cordillera(
      const [
        (0, .50),
        (.13, .22),
        (.23, .40),
        (.33, .30),
        (.45, .58),
        (.58, .42),
        (.70, .20),
        (.79, .36),
        (.87, .26),
        (1.0, .46),
      ],
      ColoresMarca.montanaLejana,
      ColoresMarca.montanaLejanaBase,
    );
    niebla(.5);
    // Las cercanas.
    cordillera(
      const [
        (0, .66),
        (.09, .46),
        (.20, .60),
        (.30, .50),
        (.44, .74),
        (.62, .62),
        (.74, .44),
        (.84, .62),
        (.93, .52),
        (1.0, .60),
      ],
      ColoresMarca.montanaCercana,
      ColoresMarca.montanaCercanaBase,
    );
    niebla(.64);

    // Arbolitos sobre las laderas, para que el paisaje tenga vida.
    for (var i = 0; i < 14; i++) {
      final x = w * (0.04 + azar.nextDouble() * 0.92);
      final y = h * (0.6 + azar.nextDouble() * 0.12);
      final radio = 3.5 + azar.nextDouble() * 3.5;
      canvas
        ..drawRect(
          Rect.fromLTWH(x - 0.7, y, 1.4, radio * 0.9),
          Paint()..color = const Color(0x664A3A2A),
        )
        ..drawCircle(
          Offset(x, y),
          radio,
          Paint()..color = const Color(0xCC2F5F37),
        )
        ..drawCircle(
          Offset(x - radio * 0.3, y - radio * 0.3),
          radio * 0.5,
          Paint()..color = const Color(0x886BA05E),
        );
    }

    // El sembrío de adelante, con el borde de abajo ondulado.
    final campo = Path()
      ..moveTo(0, h * .72)
      ..quadraticBezierTo(w * .22, h * .56, w * .48, h * .76)
      ..quadraticBezierTo(w * .76, h * .94, w, h * .68)
      ..lineTo(w, base - 6)
      ..quadraticBezierTo(w * .68, base + 10, w * .45, base - 4)
      ..quadraticBezierTo(w * .22, base - 18, 0, base)
      ..close();
    canvas
      ..drawPath(
        campo,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, h * .6),
            Offset(0, base),
            const [ColoresMarca.sembrio, ColoresMarca.verdeOscuro],
          ),
      )
      ..save()
      ..clipPath(campo);
    final surco = Paint()
      ..color = ColoresMarca.verdeSuave.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    // Surcos finos que se abren desde el horizonte.
    for (var i = 0; i < 12; i++) {
      canvas
        ..drawPath(
          Path()
            ..moveTo(w * .58, h * .66)
            ..quadraticBezierTo(
              w * .28,
              h * (.68 + i * .030),
              -10,
              h * .66 + i * 9,
            ),
          surco,
        )
        ..drawPath(
          Path()
            ..moveTo(w * .58, h * .66)
            ..quadraticBezierTo(
              w * .84,
              h * (.74 + i * .045),
              w + 10,
              h * .62 + i * 11,
            ),
          surco,
        );
    }
    canvas.restore();

    // Ramitas delgadas a los lados.
    for (final lado in const [-1.0, 1.0]) {
      Offset punto(double dentro, double y) =>
          Offset(lado < 0 ? dentro : w - dentro, y);
      dibujarRama(
        canvas,
        desde: punto(8, h * .62),
        control: punto(12, h * .22),
        hasta: punto(36, -h * .14),
        hoja: 15,
        hojas: 9,
        grosor: 1.2,
        color: ColoresMarca.rama,
      );
      dibujarRama(
        canvas,
        desde: punto(6, base + 56),
        control: punto(10, base + 24),
        hasta: punto(18, base - 22),
        hoja: 13,
        hojas: 7,
        grosor: 1,
        color: ColoresMarca.verdeSuave,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorPaisaje anterior) => false;
}
