import 'dart:async';

import 'package:flutter/material.dart';

import '../recursos/imagenes.dart';
import '../l10n/traductor.dart';

/// Marca de Surca: la canasta sobre los surcos.
///
/// Sin [armado] se muestra la imagen completa. Con [armado] el logo se forma
/// uniendo sus piezas: de 0 (separadas) a 1 (el logo completo).
class SurcaLogo extends StatelessWidget {
  const SurcaLogo({super.key, this.width = 220, this.armado});

  final double width;
  final Animation<double>? armado;

  static const _completo = Imagenes.logo;

  /// Proporción de la imagen original (330 de alto por 379 de ancho).
  static const _proporcion = 330 / 379;

  /// Carga las imágenes antes de dibujar, para que ninguna pieza aparezca tarde.
  static Future<void> precargar() => Future.wait([
    for (final ruta in [_completo, for (final p in _piezas) p.ruta])
      _cargar(AssetImage(ruta)),
  ]);

  static Future<void> _cargar(ImageProvider imagen) {
    final listo = Completer<void>();
    final flujo = imagen.resolve(ImageConfiguration.empty);
    late final ImageStreamListener oyente;
    void terminar() {
      flujo.removeListener(oyente);
      if (!listo.isCompleted) listo.complete();
    }

    oyente = ImageStreamListener(
      (_, _) => terminar(),
      onError: (_, _) => terminar(),
    );
    flujo.addListener(oyente);
    return listo.future;
  }

  @override
  Widget build(BuildContext context) {
    final animacion = armado;
    return Semantics(
      label: 'Logo de Surca'.tr,
      image: true,
      child: SizedBox(
        width: width,
        height: width * _proporcion,
        child: animacion == null
            ? Image.asset(_completo, excludeFromSemantics: true)
            : AnimatedBuilder(
                animation: animacion,
                builder: (context, _) => Stack(
                  clipBehavior: Clip.none,
                  fit: StackFit.expand,
                  children: [
                    for (final pieza in _piezas)
                      pieza.dibujar(animacion.value, width),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Una parte del logo y la manera en que llega a su lugar.
class _Pieza {
  const _Pieza(
    this.nombre, {
    required this.desde,
    required this.inicio,
    required this.fin,
    this.curva = Curves.easeOutCubic,
    this.escala = 1,
  });

  final String nombre;

  /// Punto de partida, como fracción del ancho del logo.
  final Offset desde;

  /// Tramo de la animación en el que se mueve.
  final double inicio;
  final double fin;
  final Curve curva;

  /// Tamaño con el que empieza.
  final double escala;

  String get ruta => Imagenes.piezaLogo(nombre);

  Widget dibujar(double valor, double ancho) {
    final tramo = ((valor - inicio) / (fin - inicio)).clamp(0.0, 1.0);
    final avance = curva.transform(tramo);
    return Opacity(
      opacity: (tramo * 2).clamp(0.0, 1.0),
      child: Transform.translate(
        offset: desde * (ancho * (1 - avance)),
        child: Transform.scale(
          scale: escala + (1 - escala) * avance,
          // Las verduras crecen desde el borde de la canasta.
          alignment: const Alignment(0, -0.27),
          child: Image.asset(
            ruta,
            excludeFromSemantics: true,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}

const _suave = Cubic(0.22, 1.2, 0.36, 1); // llega con un rebote muy leve

/// De atrás hacia adelante: primero lo que queda detrás de la canasta.
const _piezas = <_Pieza>[
  _Pieza(
    'hoja_izquierda',
    desde: Offset(-0.04, 0.2),
    inicio: 0.58,
    fin: 0.86,
    curva: _suave,
    escala: 0.6,
  ),
  _Pieza(
    'hoja_centro',
    desde: Offset(0, 0.22),
    inicio: 0.63,
    fin: 0.91,
    curva: _suave,
    escala: 0.6,
  ),
  _Pieza(
    'rabano',
    desde: Offset(0.04, 0.2),
    inicio: 0.68,
    fin: 0.95,
    curva: _suave,
    escala: 0.6,
  ),
  _Pieza(
    'manzana',
    desde: Offset(0, 0.18),
    inicio: 0.70,
    fin: 0.96,
    curva: _suave,
    escala: 0.7,
  ),
  _Pieza(
    'botella',
    desde: Offset(0.06, 0.18),
    inicio: 0.74,
    fin: 1.0,
    curva: _suave,
    escala: 0.7,
  ),
  _Pieza(
    'canasta',
    desde: Offset(0, -0.32),
    inicio: 0.34,
    fin: 0.70,
    curva: _suave,
  ),
  _Pieza('loma_izquierda', desde: Offset(-0.35, 0), inicio: 0.22, fin: 0.58),
  _Pieza('loma_derecha', desde: Offset(0.35, 0), inicio: 0.22, fin: 0.58),
  _Pieza('surco_1', desde: Offset(-0.42, -0.04), inicio: 0.08, fin: 0.46),
  _Pieza('surco_2', desde: Offset(-0.42, 0.02), inicio: 0.13, fin: 0.51),
  _Pieza('surco_3', desde: Offset(-0.42, 0.08), inicio: 0.18, fin: 0.56),
  _Pieza('surco_4', desde: Offset(-0.34, 0.26), inicio: 0.0, fin: 0.42),
  _Pieza('surco_5', desde: Offset(0.34, 0.24), inicio: 0.05, fin: 0.47),
  _Pieza('surco_6', desde: Offset(0.40, 0.18), inicio: 0.10, fin: 0.52),
];
