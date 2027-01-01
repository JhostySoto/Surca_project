import 'dart:typed_data';

import '../../models/demanda.dart';
import '../../models/pedido.dart';
import '../../models/perfil_productor.dart';
import '../../models/producto.dart';
import '../../models/usuario.dart';
import '../entregas.dart';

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

/// Lo que se guarda del repartidor en la base.
typedef FichaRepartidor = ({
  String telefono,
  String sector,
  String vehiculo,
  String cilindraje,
  String placa,
});

/// Una nube que además guarda la foto de perfil.
abstract class NubeConFotos implements Nube {
  /// La foto propia, o null si no ha subido ninguna.
  Future<Uint8List?> leerFotoPerfil();

  Future<void> subirFotoPerfil(Uint8List foto);
}

/// Una nube que además guarda cuentas de repartidor.
abstract class NubeConRepartidor implements Nube {
  Future<FichaRepartidor> leerRepartidor();

  Future<bool> leerDisponible();

  Future<void> cambiarDisponible(bool disponible);

  /// [licencia], [turnos] y [cedula] solo se mandan al registrarse.
  Future<void> guardarRepartidor(
    FichaRepartidor ficha, {
    bool? licencia,
    List<String>? turnos,
    String? cedula,
  });
}

/// Un servidor que además revisa a los repartidores antes de que trabajen.
abstract class NubeConRevision implements NubeConRepartidor {
  /// Cómo va la revisión de la cuenta, o null si el servidor todavía no revisa.
  Future<RevisionRepartidor?> leerRevision();

  /// Sube una foto de evidencia: 'vehiculo', 'vehiculo2' o 'licencia'.
  Future<void> subirDocumento(String documento, Uint8List foto);
}

/// [estado] es 'pendiente', 'aprobado' o 'rechazado'.
typedef RevisionRepartidor = ({
  String estado,
  String motivo,
  List<String> documentos,
});

/// Una nube que además guarda las estrellas de los productores.
abstract class NubeConCalificaciones implements Nube {
  Future<
    ({
      Map<String, ({double promedio, int total})> promedios,
      Map<String, int> mias,
    })
  >
  leerCalificaciones();

  Future<void> calificarPedido(String pedidoId, int estrellas);
}

/// Una nube que además maneja las entregas a domicilio.
abstract class NubeConEntregas implements Nube {
  /// [activo] es falso si el servidor todavía no tiene entregas.
  Future<({bool activo, Map<String, EntregaPedido> entregas})> misEntregas();

  Future<void> guardarEntrega(String pedidoId, DatosEntrega datos);

  Future<void> calificarRepartidor(String pedidoId, int estrellas);

  /// Lo que ve el repartidor, o null si todavía no hay entregas.
  Future<Repartos?> leerRepartos();

  Future<void> tomarReparto(String id);

  Future<void> entregarReparto(String id);
}

/// Una nube que habla con la API de Surca: además publica sin duplicar y
/// maneja los pedidos. El servidor decide precios y existencias.
abstract class NubeConPedidos implements Nube {
  /// Avisa al servidor que se cerró la sesión, antes de borrarla del equipo.
  Future<void> anularSesion();

  Future<List<Producto>> misProductos();

  /// La estimación guardada de un producto propio; null si todavía no hay.
  Future<DemandaEstimada?> leerDemanda(Producto producto);

  /// Repetir la misma [claveIdempotencia] devuelve el producto ya publicado.
  Future<Producto> publicarProducto({
    required String nombre,
    required Categoria categoria,
    required int precioCentavos,
    required String unidad,
    required int cantidad,
    required String descripcion,
    required String claveIdempotencia,
    String imagen,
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
