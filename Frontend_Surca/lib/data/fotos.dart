import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Abre la cámara o la galería y devuelve la foto, o null si se canceló.
typedef ElegirFoto = Future<Uint8List?> Function(ImageSource origen);

/// Pide la foto ya reducida, para que no pese demasiado al enviarla.
Future<Uint8List?> elegirFotoDelTelefono(ImageSource origen) async {
  final foto = await ImagePicker().pickImage(
    source: origen,
    maxWidth: 1024,
    maxHeight: 1024,
    imageQuality: 80,
  );
  return foto?.readAsBytes();
}

/// Mientras no haya servidor, la foto propia se guarda como texto en el mismo
/// campo donde las demás tienen su ruta.
String fotoComoTexto(Uint8List bytes) =>
    'data:image/jpeg;base64,${base64Encode(bytes)}';

final Map<String, ImageProvider> _propias = {};

/// La imagen de un producto, sea una de la app o una foto propia.
ImageProvider imagenDeProducto(String ruta) {
  // Las subidas al servidor llegan como dirección.
  if (ruta.startsWith('http')) return NetworkImage(ruta);
  if (!ruta.startsWith('data:')) return AssetImage(ruta);
  // Se guarda para no convertir el texto cada vez que se dibuja.
  return _propias.putIfAbsent(
    ruta,
    () => MemoryImage(UriData.parse(ruta).contentAsBytes()),
  );
}
