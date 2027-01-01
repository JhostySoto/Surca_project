import '../l10n/traductor.dart';

/// Tipo de cuenta. El nombre coincide con el valor guardado en la base de datos.
enum Rol {
  productor('Productor'),
  comprador('Comprador'),

  repartidor('Repartidor'),

  /// Nadie lo elige al registrarse: se asigna en la base de datos.
  admin('Administrador'),

  /// Un administrador que además cambia el rol de otras cuentas.
  superadmin('Superadministrador');

  const Rol(this._etiqueta);

  /// Texto que ve la persona en la app.
  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
}

/// Persona que inició sesión. Nunca lleva la contraseña.
class Usuario {
  const Usuario({
    required this.nombre,
    required this.correo,
    required this.rol,
    this.telefono = '',
    this.sector = '',
  });

  final String nombre;
  final String correo;
  final Rol rol;

  /// Datos opcionales; vacíos si la persona no los ha escrito.
  final String telefono;
  final String sector;
}
