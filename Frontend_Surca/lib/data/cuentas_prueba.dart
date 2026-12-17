import '../models/usuario.dart';

/// CUENTAS DE PRUEBA para entrar sin registrarse mientras no exista la API.
///
/// Solo se cargan al ejecutar en modo de desarrollo (`flutter run`); no van en
/// la versión que se publica. No usar estas claves en ningún otro servicio.
const cuentasPrueba = <({Usuario usuario, String contrasena})>[
  (
    usuario: Usuario(
      nombre: 'Productor de Prueba',
      correo: 'productor@surca.test',
      rol: Rol.productor,
    ),
    contrasena: 'SurcaProductor1',
  ),
  (
    usuario: Usuario(
      nombre: 'Comprador de Prueba',
      correo: 'comprador@surca.test',
      rol: Rol.comprador,
    ),
    contrasena: 'SurcaComprador1',
  ),
  (
    usuario: Usuario(
      nombre: 'Administrador de Prueba',
      correo: 'admin@surca.test',
      rol: Rol.admin,
    ),
    contrasena: 'SurcaAdmin1',
  ),
  (
    usuario: Usuario(
      nombre: 'Repartidor de Prueba',
      correo: 'repartidor@surca.test',
      rol: Rol.repartidor,
    ),
    contrasena: 'SurcaRepartidor1',
  ),
];
