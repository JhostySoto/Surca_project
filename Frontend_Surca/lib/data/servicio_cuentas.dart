import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import 'api_simulada.dart';
import 'cuentas_prueba.dart';

/// Registro e inicio de sesión mientras no exista la API real.
///
/// Las cuentas se guardan SOLO EN MEMORIA: se pierden al cerrar la app.
/// Con la API, la contraseña viajará por HTTPS y se guardará con hash.
class ServicioCuentas {
  ServicioCuentas({this.demora = const Duration(milliseconds: 900)}) {
    _cargarPrueba();
  }

  /// La que usa toda la app.
  static final instancia = ServicioCuentas();

  final Duration demora;
  final Map<String, ({Usuario usuario, String contrasena})> _cuentas = {};

  Usuario? usuarioActual;

  String _normaliza(String correo) => correo.trim().toLowerCase();

  /// POST /api/usuarios
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
    required Rol rol,
  }) async {
    await Future<void>.delayed(demora);
    final clave = _normaliza(correo);
    if (_cuentas.containsKey(clave)) {
      throw const ApiException('Ese correo ya está registrado. Inicia sesión.');
    }
    final usuario = Usuario(nombre: nombre.trim(), correo: clave, rol: rol);
    _cuentas[clave] = (usuario: usuario, contrasena: contrasena);
    return usuarioActual = usuario;
  }

  /// POST /api/sesion
  Future<Usuario> iniciarSesion(String correo, String contrasena) async {
    await Future<void>.delayed(demora);
    final cuenta = _cuentas[_normaliza(correo)];
    // El mensaje es el mismo en los dos casos para no revelar si el correo existe.
    if (cuenta == null || cuenta.contrasena != contrasena) {
      throw const ApiException('Correo o contraseña incorrectos.');
    }
    return usuarioActual = cuenta.usuario;
  }

  /// PUT /api/usuarios/yo
  Future<Usuario> actualizarPerfil({
    required String nombre,
    required String telefono,
    required String sector,
  }) async {
    await Future<void>.delayed(demora);
    final actual = usuarioActual;
    final cuenta = actual == null ? null : _cuentas[actual.correo];
    if (actual == null || cuenta == null) {
      throw const ApiException('Inicia sesión otra vez.');
    }
    if (nombre.trim().isEmpty) {
      throw const ApiException('Escribe tu nombre.');
    }
    final usuario = Usuario(
      nombre: nombre.trim(),
      correo: actual.correo,
      rol: actual.rol,
      telefono: telefono.trim(),
      sector: sector.trim(),
    );
    _cuentas[actual.correo] = (usuario: usuario, contrasena: cuenta.contrasena);
    return usuarioActual = usuario;
  }

  /// Pide recuperar la contraseña. SIMULADO: no envía ningún correo. Con
  /// Firebase Authentication será `sendPasswordResetEmail`.
  Future<void> pedirRecuperacion(String correo) => Future<void>.delayed(demora);

  void cerrarSesion() => usuarioActual = null;

  /// Deja el servicio como al abrir la app. Lo usan las pruebas.
  void limpiar() {
    _cuentas.clear();
    usuarioActual = null;
    _cargarPrueba();
  }

  /// Las cuentas de prueba solo existen en modo de desarrollo.
  void _cargarPrueba() {
    if (!kDebugMode) return;
    for (final cuenta in cuentasPrueba) {
      _cuentas[cuenta.usuario.correo] = cuenta;
    }
  }
}
