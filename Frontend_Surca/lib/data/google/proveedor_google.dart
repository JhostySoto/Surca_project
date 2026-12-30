import 'package:flutter/foundation.dart';

import '../../l10n/traductor.dart';

/// Cuenta que Google entrega al iniciar sesión.
class CuentaGoogle {
  const CuentaGoogle({required this.nombre, required this.correo, this.uid});

  final String nombre;
  final String correo;

  /// Identificador en Firebase. Es null en la cuenta simulada.
  final String? uid;
}

/// Quien habla con Google. En las pruebas se reemplaza por uno falso.
abstract class ProveedorGoogle {
  /// Mientras Firebase no esté configurado no hay inicio con Google.
  static ProveedorGoogle get instancia => actual.value;
  static set instancia(ProveedorGoogle nuevo) => actual.value = nuevo;

  /// Firebase tarda en prepararse: el botón escucha aquí para aparecer apenas
  /// esté listo, aunque la pantalla ya esté abierta.
  static final actual = ValueNotifier<ProveedorGoogle>(const _SinGoogle());

  /// Si se puede mostrar el botón de Google.
  bool get disponible;

  /// Devuelve null si la persona cerró la ventana sin elegir una cuenta.
  Future<CuentaGoogle?> entrar();

  /// Cierra la sesión de Google para poder elegir otra cuenta.
  Future<void> salir();
}

class _SinGoogle implements ProveedorGoogle {
  const _SinGoogle();

  @override
  bool get disponible => false;

  @override
  Future<CuentaGoogle?> entrar() async => null;

  @override
  Future<void> salir() async {}
}

/// SIMULADO. Sirve para probar el flujo en modo de desarrollo sin Firebase.
/// Entrega siempre la misma cuenta inventada y no habla con Google. En la
/// versión que se publica nunca se activa.
class GoogleSimulado implements ProveedorGoogle {
  const GoogleSimulado();

  @override
  bool get disponible => true;

  @override
  Future<CuentaGoogle?> entrar() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return CuentaGoogle(
      nombre: 'Persona de Google (simulada)'.tr,
      correo: 'demo.google@surca.test',
    );
  }

  @override
  Future<void> salir() async {}
}
