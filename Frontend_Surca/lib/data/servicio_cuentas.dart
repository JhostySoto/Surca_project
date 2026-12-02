import 'package:flutter/foundation.dart';

import '../models/perfil_productor.dart';
import '../models/usuario.dart';
import 'almacen_productores.dart';
import 'api_simulada.dart';
import 'cuentas_prueba.dart';
import 'google/proveedor_google.dart';
import 'nube/nube.dart';

/// Registro e inicio de sesión.
///
/// Con la [Nube] activa (Firebase) las cuentas y los datos del productor se
/// guardan en línea y siguen ahí al cerrar la app. Sin ella (pruebas, o un
/// teléfono sin Firebase) se guardan SOLO EN MEMORIA y se pierden al cerrar.
class ServicioCuentas {
  ServicioCuentas({this.demora = const Duration(milliseconds: 900)}) {
    _cargarPrueba();
  }

  /// La que usa toda la app.
  static final instancia = ServicioCuentas();

  final Duration demora;
  final Map<String, ({Usuario usuario, String contrasena})> _cuentas = {};

  Usuario? usuarioActual;

  /// La cuenta con correo todavía no abrió el enlace de activación. Mientras
  /// sea verdadero no se entra a la app.
  bool correoPendiente = false;

  /// Vuelve a enviar el correo de activación.
  Future<void> reenviarVerificacion() async => _nube?.enviarVerificacion();

  /// Pregunta si ya se activó la cuenta. Sin nube no hay nada que activar.
  Future<bool> comprobarVerificacion() async {
    final nube = _nube;
    if (nube == null) return true;
    final listo = await nube.correoVerificado();
    correoPendiente = !listo;
    return listo;
  }

  String _normaliza(String correo) => correo.trim().toLowerCase();

  Nube? get _nube => Nube.instancia;

  /// Al entrar un productor se trae su local desde la nube.
  Future<void> _cargarPerfilNube(Nube nube, String uid, Usuario usuario) async {
    if (usuario.rol != Rol.productor) return;
    final perfil = await nube.leerPerfil(uid);
    if (perfil != null) {
      AlmacenProductores.instancia.guardar(usuario.correo, perfil);
    }
  }

  /// POST /api/usuarios
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
    required Rol rol,
  }) async {
    final clave = _normaliza(correo);
    final usuario = Usuario(nombre: nombre.trim(), correo: clave, rol: rol);
    final nube = _nube;
    if (nube != null) {
      final uid = await nube.registrarCorreo(clave, contrasena);
      await nube.guardarUsuario(uid, usuario);
      // Si el envío falla no se pierde nada: en la pantalla de activación se
      // puede pedir otra vez.
      try {
        await nube.enviarVerificacion();
      } on ApiException {
        // Se reintenta desde el botón de reenviar.
      }
      correoPendiente = true;
      return usuarioActual = usuario;
    }
    await Future<void>.delayed(demora);
    if (_cuentas.containsKey(clave)) {
      throw const ApiException('Ese correo ya está registrado. Inicia sesión.');
    }
    _cuentas[clave] = (usuario: usuario, contrasena: contrasena);
    return usuarioActual = usuario;
  }

  /// POST /api/sesion
  Future<Usuario> iniciarSesion(String correo, String contrasena) async {
    final nube = _nube;
    final cuenta = _cuentas[_normaliza(correo)];
    if (cuenta == null && nube != null) {
      final uid = await nube.entrarConCorreo(_normaliza(correo), contrasena);
      final usuario = await nube.leerUsuario(uid);
      if (usuario == null) {
        await nube.salir();
        throw const ApiException(
          'No encontramos el perfil de esta cuenta. Crea la cuenta otra vez.',
        );
      }
      correoPendiente = !await nube.correoVerificado();
      await _cargarPerfilNube(nube, uid, usuario);
      return usuarioActual = usuario;
    }
    await Future<void>.delayed(demora);
    if (cuenta != null && cuenta.contrasena.isEmpty) {
      throw const ApiException('Esa cuenta entra con Google.');
    }
    // El mensaje es el mismo en los dos casos para no revelar si el correo existe.
    if (cuenta == null || cuenta.contrasena != contrasena) {
      throw const ApiException('Correo o contraseña incorrectos.');
    }
    return usuarioActual = cuenta.usuario;
  }

  /// Entra con Google. Si el correo ya tiene cuenta devuelve su [Usuario].
  /// Si es nuevo devuelve la [CuentaGoogle], para pedir el tipo de cuenta y
  /// terminar con [registrarConGoogle]. Devuelve null si se cerró la ventana.
  Future<({Usuario? usuario, CuentaGoogle? nueva})?> entrarConGoogle() async {
    final google = await ProveedorGoogle.instancia.entrar();
    if (google == null) return null;
    final nube = _nube;
    final uid = google.uid;
    if (nube != null && uid != null) {
      final usuario = await nube.leerUsuario(uid);
      // Google ya comprobó el correo.
      correoPendiente = false;
      if (usuario == null) return (usuario: null, nueva: google);
      await _cargarPerfilNube(nube, uid, usuario);
      return (usuario: usuarioActual = usuario, nueva: null);
    }
    final existente = _cuentas[_normaliza(google.correo)];
    if (existente != null) {
      return (usuario: usuarioActual = existente.usuario, nueva: null);
    }
    return (usuario: null, nueva: google);
  }

  /// Crea la cuenta de quien entró con Google, con el tipo que eligió.
  Future<Usuario> registrarConGoogle(CuentaGoogle cuenta, Rol rol) async {
    final correo = _normaliza(cuenta.correo);
    final nombre = cuenta.nombre.trim().isEmpty ? correo : cuenta.nombre.trim();
    final usuario = Usuario(nombre: nombre, correo: correo, rol: rol);
    final nube = _nube;
    final uid = cuenta.uid;
    if (nube != null && uid != null) await nube.guardarUsuario(uid, usuario);
    // Sin contraseña: esa cuenta solo entra con Google.
    _cuentas[correo] = (usuario: usuario, contrasena: '');
    return usuarioActual = usuario;
  }

  /// PUT /api/usuarios/yo
  Future<Usuario> actualizarPerfil({
    required String nombre,
    required String telefono,
    required String sector,
  }) async {
    final nube = _nube;
    if (nube == null) await Future<void>.delayed(demora);
    final actual = usuarioActual;
    if (actual == null) throw const ApiException('Inicia sesión otra vez.');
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
    final uid = nube?.uid;
    if (nube != null && uid != null) await nube.guardarUsuario(uid, usuario);
    final cuenta = _cuentas[actual.correo];
    if (cuenta != null) {
      _cuentas[actual.correo] = (
        usuario: usuario,
        contrasena: cuenta.contrasena,
      );
    }
    return usuarioActual = usuario;
  }

  /// El local del productor que tiene la sesión abierta, si ya lo llenó.
  PerfilProductor? get perfilProductor {
    final actual = usuarioActual;
    return actual == null
        ? null
        : AlmacenProductores.instancia.de(actual.correo);
  }

  /// PUT /api/productores/yo
  Future<PerfilProductor> guardarPerfilProductor(PerfilProductor perfil) async {
    final nube = _nube;
    if (nube == null) await Future<void>.delayed(demora);
    final actual = usuarioActual;
    if (actual == null || actual.rol != Rol.productor) {
      throw const ApiException('Inicia sesión como productor.');
    }
    // El servidor vuelve a revisar los datos aunque la app ya lo haya hecho.
    if (perfil.nombreLocal.trim().isEmpty || perfil.origen.trim().isEmpty) {
      throw const ApiException('Escribe el nombre de tu local y su origen.');
    }
    final almacen = AlmacenProductores.instancia;
    if (almacen.nombreEnUso(perfil.nombreLocal, exceptoCorreo: actual.correo)) {
      throw const ApiException('Ya hay un local con ese nombre. Prueba otro.');
    }
    final uid = nube?.uid;
    if (nube != null && uid != null) {
      // Otro productor pudo registrar el mismo nombre desde su teléfono.
      for (final otro in await nube.perfiles()) {
        if (otro.uid != uid &&
            otro.perfil.nombreLocal.toLowerCase() ==
                perfil.nombreLocal.trim().toLowerCase()) {
          throw const ApiException(
            'Ya hay un local con ese nombre. Prueba otro.',
          );
        }
      }
      await nube.guardarPerfil(uid, perfil);
    }
    almacen.guardar(actual.correo, perfil);
    return perfil;
  }

  /// Pide recuperar la contraseña. SIMULADO: no envía ningún correo. Con
  /// Firebase Authentication será `sendPasswordResetEmail`.
  Future<void> pedirRecuperacion(String correo) => Future<void>.delayed(demora);

  void cerrarSesion() {
    usuarioActual = null;
    correoPendiente = false;
    _nube?.salir();
    ProveedorGoogle.instancia.salir();
  }

  /// Deja el servicio como al abrir la app. Lo usan las pruebas.
  void limpiar() {
    _cuentas.clear();
    usuarioActual = null;
    correoPendiente = false;
    Nube.instancia = null;
    AlmacenProductores.instancia.limpiar();
    _cargarPrueba();
  }

  /// Las cuentas de prueba solo existen en modo de desarrollo.
  void _cargarPrueba() {
    if (!kDebugMode) return;
    for (final cuenta in cuentasPrueba) {
      _cuentas[cuenta.usuario.correo] = cuenta;
    }
    // El productor de prueba ya tiene su local, para entrar directo.
    AlmacenProductores.instancia.guardar(
      'productor@surca.test',
      const PerfilProductor(
        nombreLocal: 'Local de Prueba',
        tipo: 'Finca',
        origen: 'Loja (dato simulado)',
        esSimulado: true,
      ),
    );
  }
}
