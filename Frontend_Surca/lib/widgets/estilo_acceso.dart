import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

/// Los colores del ingreso en computadora, en claro y en oscuro.
class PaletaAcceso {
  const PaletaAcceso({
    required this.verde,
    required this.sobreVerde,
    required this.fondo,
    required this.tarjeta,
    required this.borde,
    required this.texto,
    required this.textoSuave,
    required this.pista,
    required this.marron,
  });

  final Color verde;

  /// Lo que se escribe encima del verde.
  final Color sobreVerde;

  /// Alrededor de la tarjeta.
  final Color fondo;
  final Color tarjeta;
  final Color borde;
  final Color texto;
  final Color textoSuave;

  /// El ejemplo dentro de un campo vacío.
  final Color pista;

  /// El segundo color de la marca, para enlaces y frases.
  final Color marron;

  static const claro = PaletaAcceso(
    verde: Color(0xFF1B3F26),
    sobreVerde: Color(0xFFFFFFFF),
    fondo: Color(0xFFFAF6EC),
    tarjeta: Color(0xFFFFFFFF),
    borde: Color(0xFFDCDBD2),
    texto: Color(0xFF26332A),
    textoSuave: Color(0xFF55605A),
    pista: Color(0xFF6B786E),
    marron: ColoresMarca.marron,
  );

  static const oscuro = PaletaAcceso(
    verde: Color(0xFFA8D09A),
    sobreVerde: Color(0xFF12200F),
    fondo: Color(0xFF0F120D),
    tarjeta: Color(0xFF1A1E17),
    borde: Color(0xFF3A4033),
    texto: Color(0xFFEDE8DC),
    textoSuave: Color(0xFFB4BCAD),
    pista: Color(0xFF8C968A),
    marron: Color(0xFFD9B48E),
  );
}

/// Avisa a los campos y botones del ingreso que van en la versión de
/// computadora: etiqueta arriba, medidas compactas y bordes suaves.
class EstiloAcceso extends InheritedWidget {
  const EstiloAcceso({super.key, required super.child});

  /// La paleta que toca según el modo de la pantalla.
  static PaletaAcceso de(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? PaletaAcceso.oscuro
      : PaletaAcceso.claro;

  static bool enTarjeta(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EstiloAcceso>() != null;

  @override
  bool updateShouldNotify(EstiloAcceso anterior) => false;
}
