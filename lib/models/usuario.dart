/// Tipo de cuenta. El nombre coincide con el valor guardado en la base de datos.
enum Rol {
  productor('Productor'),
  comprador('Comprador');

  const Rol(this.etiqueta);

  /// Texto que ve la persona en la app.
  final String etiqueta;
}

/// Persona que inició sesión. Nunca lleva la contraseña.
class Usuario {
  const Usuario({
    required this.nombre,
    required this.correo,
    required this.rol,
  });

  final String nombre;
  final String correo;
  final Rol rol;
}
