import 'package:flutter/material.dart';

import 'ingles.dart';

/// Idioma de la app. Sigue al del teléfono hasta que se usa el botón; lo
/// elegido se recuerda mientras está abierta.
class ControlIdioma extends ValueNotifier<Locale> {
  ControlIdioma._() : super(const Locale('es'));

  static final instancia = ControlIdioma._();

  bool get esIngles => value.languageCode == 'en';

  bool _aMano = false;

  /// Pone un idioma elegido antes por la persona.
  void elegir(Locale idioma) {
    _aMano = true;
    value = idioma;
  }

  void alternar() {
    _aMano = true;
    value = Locale(esIngles ? 'es' : 'en');
  }

  /// El idioma del teléfono (o el de la app en Android 13+). Con cualquier otro
  /// que no sea inglés se usa el español.
  void delTelefono(Locale idioma) {
    if (!_aMano) value = Locale(idioma.languageCode == 'en' ? 'en' : 'es');
  }
}

/// Lo que escriben los productores, ya traducido por el servidor: español → inglés.
final contenidoTraducido = <String, String>{};

/// Traduce un texto escrito en español al idioma elegido.
extension Traducido on String {
  String get tr =>
      ControlIdioma.instancia.esIngles
      ? (ingles[this] ?? contenidoTraducido[this] ?? this)
      : this;

  /// Como [tr], poniendo los datos en el lugar de {0}, {1}…
  String trCon(List<Object?> datos) => tr.replaceAllMapped(
    RegExp(r'\{(\d+)\}'),
    (m) => '${datos[int.parse(m.group(1)!)]}',
  );
}
