import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/traductor.dart';
import 'a_webp.dart';

/// Abre la cámara o la galería y devuelve la foto, o null si se canceló.
typedef ElegirFoto = Future<Uint8List?> Function(ImageSource origen);

/// Los formatos que se aceptan: JPG (o JPEG) y WebP.
enum FormatoFoto { jpg, webp }

/// El formato según los primeros bytes, no según el nombre del archivo.
FormatoFoto? formatoDeFoto(Uint8List b) {
  if (b.length < 12) return null;
  if (b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return FormatoFoto.jpg;
  String texto(int desde) => String.fromCharCodes(b, desde, desde + 4);
  if (texto(0) == 'RIFF' && texto(8) == 'WEBP') return FormatoFoto.webp;
  return null;
}

/// La foto elegida no es JPG, JPEG ni WebP.
class FotoNoAdmitida implements Exception {
  const FotoNoAdmitida();

  String get mensaje => 'Usa una foto JPG, JPEG o WEBP.'.tr;
}

/// Revisa el formato y, en la web, la pasa a WebP para que pese menos.
Future<Uint8List> prepararFoto(Uint8List foto) async {
  if (formatoDeFoto(foto) == null) throw const FotoNoAdmitida();
  return aWebp(foto);
}

/// Pide la foto ya reducida, para que no pese demasiado al enviarla.
Future<Uint8List?> elegirFotoDelTelefono(ImageSource origen) async {
  final foto = await ImagePicker().pickImage(
    source: origen,
    maxWidth: 1024,
    maxHeight: 1024,
    imageQuality: 80,
  );
  return foto == null ? null : prepararFoto(await foto.readAsBytes());
}

/// Mientras no haya servidor, la foto propia se guarda como texto en el mismo
/// campo donde las demás tienen su ruta.
String fotoComoTexto(Uint8List bytes) =>
    'data:image/${formatoDeFoto(bytes) == FormatoFoto.webp ? 'webp' : 'jpeg'};'
    'base64,${base64Encode(bytes)}';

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
