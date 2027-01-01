import 'dart:typed_data';

/// Fuera de la web no hay nada que convertir.
Future<Uint8List> aWebp(Uint8List foto) async => foto;
