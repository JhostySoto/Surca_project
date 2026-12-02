import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Canal propio con Android, atendido en `MainActivity.kt`.
const _canal = MethodChannel('ec.edu.uide.surca/compartir');

bool get puedeAbrir => defaultTargetPlatform == TargetPlatform.android;

/// El menú de Android muestra todas las apps que reciben texto.
bool get hayMenu => puedeAbrir;

void abrir(Uri enlace) {
  _pedir('abrir', enlace.toString());
}

Future<bool> abrirMenu(String texto) => _pedir('menu', texto);

/// Devuelve false si el teléfono no pudo abrir nada.
Future<bool> _pedir(String metodo, String dato) async {
  try {
    return await _canal.invokeMethod<bool>(metodo, dato) ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
