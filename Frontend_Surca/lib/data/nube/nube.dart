import '../../models/pedido.dart';
import '../../models/perfil_productor.dart';
import '../../models/producto.dart';
import '../../models/usuario.dart';

/// La base de datos en internet (Firebase). Mientras [instancia] sea null la
/// app guarda todo en memoria, como antes.
///
/// Todo lo que sale de aquí puede fallar por falta de conexión: lanza
/// `ApiException` con un mensaje para la persona.
abstract class Nube {
  static Nube? instancia;

  /// Identificador de la persona que tiene la sesión abierta en la nube.
  String? get uid;

  /// Crea una cuenta con correo y contraseña y devuelve su identificador.
  Future<String> registrarCorreo(String correo, String contrasena);

  /// Entra con correo y contraseña y devuelve el identificador.
  Future<String> entrarConCorreo(String correo, String contrasena);

  /// Envía el correo con el enlace para activar la cuenta.
  Future<void> enviarVerificacion();

  /// Si la persona ya abrió el enlace de activación. Vuelve a consultarlo a
  /// Firebase y renueva el permiso de la sesión.
  Future<bool> correoVerificado();

  /// La persona que ya había entrado antes en este teléfono, o null.
  Future<String?> sesionGuardada();

  /// Envía el correo para crear una contraseña nueva. No avisa si la cuenta
  /// no existe, para no revelarlo.
  Future<void> enviarRecuperacion(String correo);

  /// Cierra la sesión de la nube.
  Future<void> salir();

  Future<Usuario?> leerUsuario(String uid);
  Future<void> guardarUsuario(String uid, Usuario usuario);

  Future<PerfilProductor?> leerPerfil(String uid);
  Future<void> guardarPerfil(String uid, PerfilProductor perfil);

  /// Los locales de todos los productores.
  Future<List<({String uid, PerfilProductor perfil})>> perfiles();

  /// Guarda un producto. Repetir el mismo [Producto.id] lo reemplaza, así un
  /// reintento no lo duplica.
  Future<void> guardarProducto(String uid, Producto producto);

  /// Retira un producto del productor. No se borra: queda guardado, marcado
  /// como eliminado, y deja de aparecer en [productos].
  Future<void> eliminarProducto(String uid, String id);

  /// Pone el nombre actual del local en todos los productos de ese productor.
  Future<void> renombrarProductos(String uid, String nombreLocal);

  /// Todos los productos publicados, del más reciente al más antiguo. No
  /// incluye los eliminados.
  Future<List<({String uid, Producto producto})>> productos();
}

/// Una nube que habla con la API de Surca: además publica sin duplicar y
/// maneja los pedidos. El servidor decide precios y existencias.
abstract class NubeConPedidos implements Nube {
  /// Avisa al servidor que se cerró la sesión, antes de borrarla del equipo.
  Future<void> anularSesion();

  Future<List<Producto>> misProductos();

  /// Repetir la misma [claveIdempotencia] devuelve el producto ya publicado.
  Future<Producto> publicarProducto({
    required String nombre,
    required Categoria categoria,
    required int precioCentavos,
    required String unidad,
    required int cantidad,
    required String descripcion,
    required String claveIdempotencia,
  });

  /// Guarda nombre, precios y existencias de un producto propio.
  Future<Producto> cambiarProducto(Producto producto);

  Future<Pedido> crearPedido({
    required Producto producto,
    required int cantidad,
    required String claveIdempotencia,
  });

  Future<List<Pedido>> misPedidos();
  Future<List<PedidoRecibido>> pedidosRecibidos();
  Future<void> cambiarEstadoPedido(String id, EstadoPedido estado);
}
