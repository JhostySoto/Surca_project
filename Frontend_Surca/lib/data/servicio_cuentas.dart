import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/perfil_productor.dart';
import '../models/usuario.dart';
import 'almacen_productores.dart';
import 'almacen_productos.dart';
import 'api_simulada.dart';
import 'cache_catalogo.dart';
import 'cuentas_prueba.dart';
import 'disponibilidad.dart';
import 'google/proveedor_google.dart';
import 'nube/nube.dart';
import 'registro_salida.dart';
import '../l10n/traductor.dart';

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

  /// Tiempo fuera de la app tras el que se pide ingresar otra vez.
  static const inactividad = Duration(hours: 1);

  /// Contraseñas equivocadas seguidas que se admiten por correo.
  static const maxIntentos = 5;
  static const esperaTrasFallos = Duration(minutes: 5);

  RegistroSalida salida = RegistroSalidaMemoria();

  /// El reloj. Las pruebas lo adelantan.
  DateTime Function() ahora = DateTime.now;

  final Map<String, ({int fallos, DateTime desde})> _intentos = {};

  Future<void> anotarSalida() async {
    if (usuarioActual != null) await salida.guardar(ahora());
  }

  Future<bool> _caducada() async {
    final cuando = await salida.leer();
    return cuando != null && ahora().difference(cuando) > inactividad;
  }

  /// Al volver a la app. Si pasó más de una hora cierra la sesión y devuelve
  /// verdadero.
  Future<bool> volver() async {
    if (usuarioActual == null) return false;
    if (await _caducada()) {
      // El servidor ya la da por vencida: no hace falta cerrar otros equipos.
      cerrarSesion(anular: false);
      return true;
    }
    await salida.guardar(ahora());
    return false;
  }

  void _exigirIntentos(String clave) {
    final previo = _intentos[clave];
    if (previo == null) return;
    if (ahora().difference(previo.desde) >= esperaTrasFallos) {
      _intentos.remove(clave);
    } else if (previo.fallos >= maxIntentos) {
      throw ApiException(
        'Demasiados intentos. Espera unos minutos e inténtalo otra vez.'.tr,
      );
    }
  }

  void _anotarFallo(String clave) => _intentos[clave] = (
    fallos: (_intentos[clave]?.fallos ?? 0) + 1,
    desde: ahora(),
  );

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

  /// El arranque de Firebase y la sesión guardada, mientras está en marcha.
  /// Entrar o registrarse espera a que termine, para no guardar en memoria lo
  /// que debe ir en línea.
  Future<void>? _arranque;

  /// Lo que falta del arranque, o null si ya terminó.
  Future<void>? get listo => _arranque;

  Future<void> _esperarArranque() async {
    final pendiente = _arranque;
    if (pendiente != null) await pendiente;
  }

  /// Verdadero si la app debía conectarse al servidor y no pudo.
  bool sinServidor = false;

  /// Recibe el arranque de Firebase y después recupera la sesión.
  Future<void> preparar(Future<void> inicio) =>
      _arranque = _arrancar(inicio).whenComplete(() => _arranque = null);

  Future<void> _arrancar(Future<void> inicio) async {
    try {
      await inicio;
      await restaurarSesion();
    } catch (e) {
      // Sin sesión recuperada la persona entra como siempre.
      debugPrint('No se pudo recuperar la sesión: {0}'.trCon([e]));
    }
  }

  /// Vuelve a abrir la sesión que quedó guardada en el teléfono.
  Future<Usuario?> restaurarSesion() async {
    final nube = _nube;
    if (nube == null || usuarioActual != null) return usuarioActual;
    final uid = await nube.sesionGuardada();
    if (uid == null) return null;
    if (await _caducada()) {
      await nube.salir();
      await ProveedorGoogle.instancia.salir();
      await salida.guardar(null);
      await CacheCatalogo.instancia?.borrarSesion();
      return null;
    }
    try {
      final usuario = await nube.leerUsuario(uid);
      if (usuario == null) return null;
      final pendiente = !await nube.correoVerificado();
      await _cargarPerfilNube(nube, uid, usuario);
      correoPendiente = pendiente;
      if (!pendiente) {
        await CacheCatalogo.instancia?.guardarSesion(uid, usuario);
      }
      return usuarioActual = usuario;
    } on SinConexion {
      // Sin red: entra quien ya había entrado, para ver el catálogo guardado.
      final guardado = await CacheCatalogo.instancia?.leerSesion(uid);
      if (guardado == null) rethrow;
      correoPendiente = false;
      return usuarioActual = guardado;
    }
  }

  void _exigirServidor() {
    if (sinServidor) {
      throw ApiException(
        'No pudimos conectar con el servidor. Cierra la app y ábrela otra vez.'
            .tr,
      );
    }
  }

  /// Crea la cuenta en la nube. Si ya existía pero se quedó sin perfil (falló
  /// la conexión a mitad del registro) la reutiliza para terminarlo.
  Future<String> _crearCuenta(
    Nube nube,
    String correo,
    String contrasena,
  ) async {
    try {
      return await nube.registrarCorreo(correo, contrasena);
    } on ApiException {
      try {
        final uid = await nube.entrarConCorreo(correo, contrasena);
        if (await nube.leerUsuario(uid) == null) return uid;
        await nube.salir();
      } on ApiException {
        // Se informa el primer error, el del registro.
      }
      rethrow;
    }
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
    await _esperarArranque();
    _exigirServidor();
    final clave = _normaliza(correo);
    final usuario = Usuario(nombre: nombre.trim(), correo: clave, rol: rol);
    final nube = _nube;
    if (nube != null) {
      final uid = await _crearCuenta(nube, clave, contrasena);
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
      throw const CorreoEnUso();
    }
    _cuentas[clave] = (usuario: usuario, contrasena: contrasena);
    return usuarioActual = usuario;
  }

  /// Cuentas que viven en la app, como las de prueba: no tienen sesión en la
  /// nube y sus datos no van a la base.
  bool soloEnLaApp(String correo) => _cuentas.containsKey(_normaliza(correo));

  /// POST /api/sesion
  Future<Usuario> iniciarSesion(String correo, String contrasena) async {
    final clave = _normaliza(correo);
    _exigirIntentos(clave);
    try {
      final usuario = await _iniciarSesion(correo, contrasena);
      _intentos.remove(clave);
      await _marcarRepartidor(usuario, true);
      return usuario;
    } on CredencialesInvalidas {
      _anotarFallo(clave);
      rethrow;
    }
  }

  Future<Usuario> _iniciarSesion(String correo, String contrasena) async {
    await _esperarArranque();
    final cuenta = _cuentas[_normaliza(correo)];
    if (cuenta == null) _exigirServidor();
    final nube = _nube;
    if (cuenta == null && nube != null) {
      final uid = await nube.entrarConCorreo(_normaliza(correo), contrasena);
      final usuario = await nube.leerUsuario(uid);
      if (usuario == null) {
        await nube.salir();
        throw ApiException(
          'A tu cuenta le falta el perfil. Toca Crear cuenta y usa el mismo '
                  'correo y contraseña para terminarla.'
              .tr,
        );
      }
      correoPendiente = !await nube.correoVerificado();
      await _cargarPerfilNube(nube, uid, usuario);
      return usuarioActual = usuario;
    }
    await Future<void>.delayed(demora);
    if (cuenta != null && cuenta.contrasena.isEmpty) {
      // Tampoco aquí se revela que la cuenta existe.
      throw CredencialesInvalidas('Correo o contraseña incorrectos.'.tr);
    }
    // El mensaje es el mismo en los dos casos para no revelar si el correo existe.
    if (cuenta == null || cuenta.contrasena != contrasena) {
      throw CredencialesInvalidas('Correo o contraseña incorrectos.'.tr);
    }
    return usuarioActual = cuenta.usuario;
  }

  /// Entra con Google. Si el correo ya tiene cuenta devuelve su [Usuario].
  /// Si es nuevo devuelve la [CuentaGoogle], para pedir el tipo de cuenta y
  /// terminar con [registrarConGoogle]. Devuelve null si se cerró la ventana.
  Future<({Usuario? usuario, CuentaGoogle? nueva})?> entrarConGoogle() async {
    await _esperarArranque();
    _exigirServidor();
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
      usuarioActual = usuario;
      await _marcarRepartidor(usuario, true);
      return (usuario: usuario, nueva: null);
    }
    final existente = _cuentas[_normaliza(google.correo)];
    if (existente != null) {
      await _marcarRepartidor(existente.usuario, true);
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
    if (nube != null && uid != null) {
      await nube.guardarUsuario(uid, usuario);
    } else {
      // Sin contraseña: esa cuenta solo entra con Google.
      _cuentas[correo] = (usuario: usuario, contrasena: '');
    }
    return usuarioActual = usuario;
  }

  /// El repartidor queda activo al entrar e inactivo al salir. Si no se puede
  /// avisar al servidor, entrar y salir siguen funcionando.
  Future<void> _marcarRepartidor(Usuario usuario, bool activo) async {
    if (usuario.rol != Rol.repartidor) return;
    final nube = _nube;
    if (!soloEnLaApp(usuario.correo) &&
        nube is NubeConRepartidor &&
        nube.uid != null) {
      try {
        await nube
            .cambiarDisponible(activo)
            .timeout(const Duration(seconds: 5));
      } on ApiException {
        return;
      } on TimeoutException {
        return;
      }
    }
    AlmacenDisponibilidad.guardar(usuario.nombre, activo);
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
    if (actual == null) throw ApiException('Inicia sesión otra vez.'.tr);
    if (nombre.trim().isEmpty) {
      throw ApiException('Escribe tu nombre.'.tr);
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
      throw ApiException('Inicia sesión como productor.'.tr);
    }
    // El servidor vuelve a revisar los datos aunque la app ya lo haya hecho.
    if (perfil.nombreLocal.trim().isEmpty || perfil.origen.trim().isEmpty) {
      throw ApiException('Escribe el nombre de tu local y su origen.'.tr);
    }
    final almacen = AlmacenProductores.instancia;
    if (almacen.nombreEnUso(perfil.nombreLocal, exceptoCorreo: actual.correo)) {
      throw ApiException('Ya hay un local con ese nombre. Prueba otro.'.tr);
    }
    final uid = nube?.uid;
    if (nube != null && uid != null) {
      // Otro productor pudo registrar el mismo nombre desde su teléfono. La API
      // lo revisa ella misma.
      for (final otro in [
        if (nube is! NubeConPedidos) ...await nube.perfiles(),
      ]) {
        if (otro.uid != uid &&
            otro.perfil.nombreLocal.toLowerCase() ==
                perfil.nombreLocal.trim().toLowerCase()) {
          throw ApiException('Ya hay un local con ese nombre. Prueba otro.'.tr);
        }
      }
      await nube.guardarPerfil(uid, perfil);
      // Los productos guardan el nombre del local: se actualizan con él.
      await nube.renombrarProductos(uid, perfil.nombreLocal.trim());
    }
    almacen.guardar(actual.correo, perfil);
    AlmacenProductos.instancia.renombrar(
      actual.correo,
      perfil.nombreLocal.trim(),
    );
    return perfil;
  }

  /// Pide una contraseña nueva. Con la nube se envía el correo de Firebase; sin
  /// ella es SIMULADO y no envía nada.
  Future<void> pedirRecuperacion(String correo) async {
    await _esperarArranque();
    _exigirServidor();
    final nube = _nube;
    if (nube == null) return Future<void>.delayed(demora);
    await nube.enviarRecuperacion(_normaliza(correo));
  }

  /// Con [anular], el servidor rechaza desde ahora los tokens de la sesión.
  void cerrarSesion({bool anular = true}) {
    final saliente = usuarioActual;
    usuarioActual = null;
    correoPendiente = false;
    unawaited(salida.guardar(null));
    unawaited(CacheCatalogo.instancia?.borrarSesion() ?? Future.value());
    unawaited(_salirDeLaNube(anular, saliente));
    ProveedorGoogle.instancia.salir();
  }

  Future<void> _salirDeLaNube(bool anular, Usuario? saliente) async {
    // Antes de anular la sesión, que después ya no deja escribir.
    if (saliente != null) await _marcarRepartidor(saliente, false);
    final nube = _nube;
    if (nube == null) return;
    if (anular && nube is NubeConPedidos) await nube.anularSesion();
    await nube.salir();
  }

  /// Deja el servicio como al abrir la app. Lo usan las pruebas.
  void limpiar() {
    _cuentas.clear();
    usuarioActual = null;
    correoPendiente = false;
    sinServidor = false;
    _arranque = null;
    _intentos.clear();
    salida = RegistroSalidaMemoria();
    ahora = DateTime.now;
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
