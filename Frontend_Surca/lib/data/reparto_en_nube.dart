import '../models/usuario.dart';
import '../widgets/repartidor/perfil_repartidor.dart';
import '../widgets/repartidor/vehiculo_repartidor.dart';
import 'disponibilidad.dart';
import 'nube/nube.dart';
import 'nube/nube_api.dart';
import 'servicio_cuentas.dart';

/// Une el perfil del repartidor que se ve en la app con lo guardado en la base.
/// Sin servidor, o sin una cuenta de repartidor, todo queda en memoria.

/// El servidor, o null si los datos de [cuenta] no van a la base.
NubeConRepartidor? _servidor(String cuenta) {
  final nube = Nube.instancia;
  final usuario = ServicioCuentas.instancia.usuarioActual;
  if (nube is! NubeConRepartidor) return null;
  if (usuario == null || usuario.rol != Rol.repartidor) return null;
  if (ServicioCuentas.instancia.soloEnLaApp(usuario.correo)) return null;
  return usuario.nombre == cuenta ||
          AlmacenRepartidor.de(cuenta).nombre == usuario.nombre
      ? nube
      : null;
}

/// El servidor de entregas para [cuenta], o null si se usan datos de ejemplo.
NubeConEntregas? entregasDe(String cuenta) {
  final nube = _servidor(cuenta);
  if (nube is! NubeConEntregas) return null;
  final conEntregas = nube as NubeConEntregas;
  return conEntregas.uid == null ? null : conEntregas;
}

/// Trae de la base el celular, el sector y el vehículo.
Future<void> cargarFicha(String cuenta) async {
  final nube = _servidor(cuenta);
  if (nube == null) return;
  // La app creía tener sesión, pero ya no la hay (por ejemplo, se cerró en
  // otra pestaña): se pide ingresar de nuevo en vez de consultar sin permiso.
  if (nube.uid == null) {
    // Se espera a que termine de dibujarse la pantalla antes de navegar.
    await Future<void>.delayed(Duration.zero);
    NubeApi.alVencer?.call();
    return;
  }
  final ficha = await nube.leerRepartidor();
  AlmacenDisponibilidad.guardar(cuenta, await nube.leerDisponible());
  final actual = AlmacenRepartidor.de(cuenta);
  AlmacenRepartidor.guardar(cuenta, (
    nombre: actual.nombre,
    celular: ficha.telefono,
    sector: ficha.sector,
    foto: nube is NubeConFotos
        ? await (nube as NubeConFotos).leerFotoPerfil()
        : actual.foto,
  ));
  AlmacenVehiculo.guardar(cuenta, (
    tipo: ficha.vehiculo,
    cilindraje: ficha.cilindraje,
    placa: ficha.placa,
  ));
}

/// Verdadero si la cuenta pasa por la revisión del administrador.
bool conRevision(String cuenta) => _servidor(cuenta) is NubeConRevision;

/// Cómo va esa revisión, o null si el servidor todavía no revisa.
Future<RevisionRepartidor?> cargarRevision(String cuenta) async {
  final nube = _servidor(cuenta);
  if (nube is! NubeConRevision || nube.uid == null) return null;
  return nube.leerRevision();
}

/// Guarda primero en la base y, si salió bien, en la app.
Future<void> guardarFicha(
  String cuenta, {
  DatosRepartidor? datos,
  Vehiculo? vehiculo,
}) async {
  final nube = _servidor(cuenta);
  if (nube != null) {
    final perfil = datos ?? AlmacenRepartidor.de(cuenta);
    final auto = vehiculo ?? AlmacenVehiculo.de(cuenta);
    final cuentas = ServicioCuentas.instancia;
    final usuario = cuentas.usuarioActual!;
    final actualizado = Usuario(
      nombre: perfil.nombre,
      correo: usuario.correo,
      rol: usuario.rol,
      telefono: perfil.celular,
      sector: perfil.sector,
    );
    await nube.guardarUsuario(nube.uid!, actualizado);
    await nube.guardarRepartidor((
      telefono: perfil.celular,
      sector: perfil.sector,
      vehiculo: auto.tipo,
      cilindraje: auto.cilindraje,
      placa: auto.placa,
    ));
    final foto = perfil.foto;
    if (nube is NubeConFotos &&
        foto != null &&
        foto != AlmacenRepartidor.de(cuenta).foto) {
      await (nube as NubeConFotos).subirFotoPerfil(foto);
    }
    cuentas.usuarioActual = actualizado;
    // Si cambió el nombre, sus datos se siguen encontrando con el nuevo.
    if (perfil.nombre != cuenta) {
      AlmacenRepartidor.guardar(perfil.nombre, perfil);
      AlmacenVehiculo.guardar(perfil.nombre, auto);
    }
  }
  if (datos != null) AlmacenRepartidor.guardar(cuenta, datos);
  if (vehiculo != null) AlmacenVehiculo.guardar(cuenta, vehiculo);
}

/// Guarda primero en la base y, si salió bien, en la app.
Future<void> guardarDisponibilidad(String cuenta, bool disponible) async {
  await _servidor(cuenta)?.cambiarDisponible(disponible);
  AlmacenDisponibilidad.guardar(cuenta, disponible);
}
