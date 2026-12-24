import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/almacen_navegador.dart';
import '../l10n/traductor.dart';
import '../theme/control_tema.dart';
import '../widgets/marco_telefono.dart';
import 'documentos.dart';

/// La elección de cookies de la versión web. Las necesarias siempre están; las
/// de preferencias (idioma y modo oscuro) solo si la persona las acepta.
class ControlCookies extends ChangeNotifier {
  ControlCookies._();

  static final instancia = ControlCookies._();

  static const _claveEleccion = 'surca_cookies';
  static const _claveTema = 'surca_tema';
  static const _claveIdioma = 'surca_idioma';

  /// Solo la web usa cookies: ni la app del teléfono ni su vista de prueba en
  /// el navegador (`SURCA_MARCO`). Las pruebas lo pueden cambiar.
  @visibleForTesting
  static bool soloWeb = kIsWeb && !MarcoTelefono.activo;

  /// Si esta versión usa cookies (solo la web).
  static bool get usaCookies => soloWeb;

  bool _iniciado = false;
  bool _decidido = false;
  bool _preferencias = false;
  bool _abierto = false;
  bool _publica = false;

  /// Qué hora es, para vencer la elección. Las pruebas lo cambian.
  @visibleForTesting
  DateTime Function() ahora = DateTime.now;

  bool get preferencias => _preferencias;

  /// Vuelve al estado de una primera visita.
  @visibleForTesting
  void reiniciar() {
    _iniciado = false;
    _decidido = false;
    _preferencias = false;
    _abierto = false;
    _publica = false;
    ahora = DateTime.now;
  }

  /// Si toca mostrar el aviso: se pidió cambiar la elección, o se está mirando
  /// sin cuenta y nunca se eligió o ya venció.
  bool get mostrar => soloWeb && (_abierto || (_publica && !_decidido));

  /// Se entró o se salió de la vista pública.
  void enVistaPublica(bool publica) {
    if (_publica == publica) return;
    _publica = publica;
    notifyListeners();
  }

  /// Lee la elección guardada. Se llama una vez al abrir la app.
  void iniciar() {
    if (_iniciado || !soloWeb) return;
    _iniciado = true;
    final crudo = leerDelNavegador(_claveEleccion);
    if (crudo != null) {
      try {
        final datos = jsonDecode(crudo) as Map<String, dynamic>;
        final fecha = DateTime.parse(datos['fecha'] as String);
        final vence = DateTime(
          fecha.year,
          fecha.month + TextosLegales.mesesEleccionCookies,
          fecha.day,
        );
        if (ahora().isBefore(vence)) {
          _decidido = true;
          _preferencias = datos['preferencias'] == true;
        } else {
          _olvidarPreferencias();
        }
      } catch (_) {
        borrarDelNavegador(_claveEleccion);
      }
    }
    if (_preferencias) _recordarElegido();
    ControlTema.instancia.addListener(_guardarPreferencias);
    ControlIdioma.instancia.addListener(_guardarPreferencias);
  }

  void aceptarTodas() => _decidir(preferencias: true);

  void soloNecesarias() => _decidir(preferencias: false);

  void guardar({required bool preferencias}) =>
      _decidir(preferencias: preferencias);

  /// Vuelve a mostrar el aviso para cambiar la elección.
  void reabrir() {
    _abierto = true;
    notifyListeners();
  }

  /// La X del aviso. Si ya había una elección, se conserva; si no, cerrar
  /// nunca cuenta como aceptar: quedan solo las necesarias.
  void cerrar() {
    if (!_decidido) return soloNecesarias();
    _abierto = false;
    notifyListeners();
  }

  void _decidir({required bool preferencias}) {
    _decidido = true;
    _abierto = false;
    _preferencias = preferencias;
    guardarEnElNavegador(
      _claveEleccion,
      jsonEncode({
        'version': TextosLegales.version,
        'preferencias': preferencias,
        'fecha': ahora().toIso8601String(),
      }),
    );
    if (preferencias) {
      _guardarPreferencias();
    } else {
      _olvidarPreferencias();
    }
    notifyListeners();
  }

  void _olvidarPreferencias() {
    borrarDelNavegador(_claveTema);
    borrarDelNavegador(_claveIdioma);
  }

  void _guardarPreferencias() {
    if (!_preferencias) return;
    guardarEnElNavegador(_claveTema, ControlTema.instancia.value.name);
    guardarEnElNavegador(
      _claveIdioma,
      ControlIdioma.instancia.value.languageCode,
    );
  }

  /// Pone lo que la persona había elegido en su visita anterior.
  void _recordarElegido() {
    final tema = leerDelNavegador(_claveTema);
    for (final modo in ThemeMode.values) {
      if (modo.name == tema) ControlTema.instancia.value = modo;
    }
    final idioma = leerDelNavegador(_claveIdioma);
    if (idioma == 'es' || idioma == 'en') {
      ControlIdioma.instancia.elegir(Locale(idioma!));
    }
  }
}
