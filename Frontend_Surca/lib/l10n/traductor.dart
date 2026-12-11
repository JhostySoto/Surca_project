import 'package:flutter/material.dart';

import 'ingles.dart';

/// Idioma elegido con el botón. La app abre en español y se recuerda mientras
/// está abierta.
class ControlIdioma extends ValueNotifier<Locale> {
  ControlIdioma._() : super(const Locale('es'));

  static final instancia = ControlIdioma._();

  bool get esIngles => value.languageCode == 'en';

  void alternar() => value = Locale(esIngles ? 'es' : 'en');
}

/// Traduce un texto escrito en español al idioma elegido.
extension Traducido on String {
  String get tr =>
      ControlIdioma.instancia.esIngles ? (ingles[this] ?? this) : this;

  /// Como [tr], poniendo los datos en el lugar de {0}, {1}…
  String trCon(List<Object?> datos) => tr.replaceAllMapped(
    RegExp(r'\{(\d+)\}'),
    (m) => '${datos[int.parse(m.group(1)!)]}',
  );
}
