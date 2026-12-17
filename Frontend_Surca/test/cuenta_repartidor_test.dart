import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/cuentas_prueba.dart';
import 'package:surca/models/usuario.dart';

void main() {
  test('hay una cuenta de prueba para el repartidor', () {
    final cuenta = cuentasPrueba.singleWhere(
      (c) => c.usuario.rol == Rol.repartidor,
    );
    expect(cuenta.usuario.correo, 'repartidor@surca.test');
  });
}
