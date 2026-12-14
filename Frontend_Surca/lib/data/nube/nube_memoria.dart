import '../../models/perfil_productor.dart';
import '../../models/producto.dart';
import '../../models/usuario.dart';
import '../api_simulada.dart';
import 'nube.dart';
import '../../l10n/traductor.dart';

/// Una nube falsa que vive en memoria. Se usa en las pruebas para comprobar
/// la lógica sin internet, con la misma forma que la de Firebase.
class NubeMemoria implements Nube {
  final Map<String, ({String uid, String contrasena})> _cuentas = {};
  final Map<String, Usuario> _usuarios = {};
  final Map<String, PerfilProductor> _perfiles = {};
  final Map<String, ({String uid, Producto producto})> _productos = {};
  final Set<String> _verificados = {};
  String? _uid;
  int _contador = 0;

  /// Cuántos correos de activación se enviaron.
  int enviados = 0;

  /// Simula que la persona abrió el enlace de activación.
  void verificarTodos() =>
      _verificados.addAll(_cuentas.values.map((c) => c.uid));

  /// Para probar la falta de conexión.
  bool sinConexion = false;

  void _revisar() {
    if (sinConexion) {
      throw ApiException(
        'No pudimos conectarnos. Revisa tu internet e inténtalo otra vez.'.tr,
      );
    }
  }

  /// Simula que Google entregó una cuenta y devuelve su identificador.
  String entrarComoGoogle(String correo) => _uid = _cuentas
      .putIfAbsent(correo, () => (uid: 'g${_contador++}', contrasena: ''))
      .uid;

  @override
  String? get uid => _uid;

  @override
  Future<String> registrarCorreo(String correo, String contrasena) async {
    _revisar();
    if (_cuentas.containsKey(correo)) {
      throw ApiException('Ese correo ya está registrado. Inicia sesión.'.tr);
    }
    final uid = 'c${_contador++}';
    _cuentas[correo] = (uid: uid, contrasena: contrasena);
    return _uid = uid;
  }

  @override
  Future<String> entrarConCorreo(String correo, String contrasena) async {
    _revisar();
    final cuenta = _cuentas[correo];
    if (cuenta == null || cuenta.contrasena != contrasena) {
      throw ApiException('Correo o contraseña incorrectos.'.tr);
    }
    return _uid = cuenta.uid;
  }

  @override
  Future<void> enviarVerificacion() async {
    _revisar();
    enviados++;
  }

  @override
  Future<bool> correoVerificado() async {
    _revisar();
    return _verificados.contains(_uid);
  }

  @override
  Future<String?> sesionGuardada() async {
    _revisar();
    return _uid;
  }

  /// Correos a los que se pidió una contraseña nueva.
  final List<String> recuperaciones = [];

  @override
  Future<void> enviarRecuperacion(String correo) async {
    _revisar();
    recuperaciones.add(correo);
  }

  @override
  Future<void> salir() async => _uid = null;

  /// Para probar que se creó la cuenta pero falló guardar el perfil.
  bool fallaAlGuardarUsuario = false;

  @override
  Future<void> renombrarProductos(String uid, String nombreLocal) async {
    _revisar();
    for (final e in _productos.entries.toList()) {
      if (e.value.uid != uid) continue;
      _productos[e.key] = (
        uid: uid,
        producto: e.value.producto.copyWith(productor: nombreLocal),
      );
    }
  }

  @override
  Future<Usuario?> leerUsuario(String uid) async {
    _revisar();
    return _usuarios[uid];
  }

  @override
  Future<void> guardarUsuario(String uid, Usuario usuario) async {
    _revisar();
    if (fallaAlGuardarUsuario) {
      throw ApiException('No pudimos conectarnos. Inténtalo otra vez.'.tr);
    }
    _usuarios[uid] = usuario;
  }

  @override
  Future<PerfilProductor?> leerPerfil(String uid) async {
    _revisar();
    return _perfiles[uid];
  }

  @override
  Future<void> guardarPerfil(String uid, PerfilProductor perfil) async {
    _revisar();
    _perfiles[uid] = perfil;
  }

  @override
  Future<List<({String uid, PerfilProductor perfil})>> perfiles() async {
    _revisar();
    return [for (final e in _perfiles.entries) (uid: e.key, perfil: e.value)];
  }

  @override
  Future<void> guardarProducto(String uid, Producto producto) async {
    _revisar();
    _productos.remove(producto.id);
    // Volver a guardarlo con el mismo identificador lo restituye.
    _eliminados.remove(producto.id);
    _productos[producto.id] = (uid: uid, producto: producto);
  }

  @override
  Future<void> eliminarProducto(String uid, String id) async {
    _revisar();
    // Borrado lógico, como en la nube: se guarda y deja de mostrarse.
    if (_productos[id]?.uid == uid) _eliminados.add(id);
  }

  /// Productos eliminados. Siguen guardados, igual que en la nube.
  final _eliminados = <String>{};

  /// Para comprobar en las pruebas que no se perdió nada.
  Set<String> get eliminadosGuardados => Set.unmodifiable(_eliminados);

  @override
  Future<List<({String uid, Producto producto})>> productos() async {
    _revisar();
    return [
      for (final e in _productos.entries.toList().reversed)
        if (!_eliminados.contains(e.key)) e.value,
    ];
  }
}
