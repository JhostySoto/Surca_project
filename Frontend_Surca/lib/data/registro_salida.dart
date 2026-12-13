import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Cuándo se salió de la app con la sesión abierta.
abstract class RegistroSalida {
  Future<DateTime?> leer();

  /// Con null se borra el registro.
  Future<void> guardar(DateTime? cuando);
}

/// Solo mientras la app sigue viva: la web y las pruebas.
class RegistroSalidaMemoria implements RegistroSalida {
  DateTime? _cuando;

  @override
  Future<DateTime?> leer() async => _cuando;

  @override
  Future<void> guardar(DateTime? cuando) async => _cuando = cuando;
}

/// En el teléfono se guarda en un archivo de la app, para que cuente aunque el
/// sistema la haya cerrado.
class RegistroSalidaArchivo implements RegistroSalida {
  Future<File> get _archivo async =>
      File('${(await getApplicationSupportDirectory()).path}/ultima_salida');

  @override
  Future<DateTime?> leer() async {
    try {
      final milis = int.tryParse(await (await _archivo).readAsString());
      return milis == null ? null : DateTime.fromMillisecondsSinceEpoch(milis);
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> guardar(DateTime? cuando) async {
    try {
      final archivo = await _archivo;
      if (cuando != null) {
        await archivo.writeAsString('${cuando.millisecondsSinceEpoch}');
      } else if (await archivo.exists()) {
        await archivo.delete();
      }
    } on FileSystemException {
      // Sin el registro, el servidor sigue venciendo la sesión.
    }
  }
}
