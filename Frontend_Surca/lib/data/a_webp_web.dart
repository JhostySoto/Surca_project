import 'dart:js_interop';
import 'dart:typed_data';

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> partes);
  external String get type;
  external int get size;
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

extension type _Mapa._(JSObject _) implements JSObject {
  external int get width;
  external int get height;
  external void close();
}

@JS('createImageBitmap')
external JSPromise<_Mapa> _crearMapa(_Blob blob);

extension type _Pincel._(JSObject _) implements JSObject {
  external void drawImage(_Mapa imagen, int x, int y);
}

extension type _Opciones._(JSObject _) implements JSObject {
  external factory _Opciones({String type, double quality});
}

@JS('OffscreenCanvas')
extension type _Lienzo._(JSObject _) implements JSObject {
  external factory _Lienzo(int ancho, int alto);
  external _Pincel getContext(String tipo);
  external JSPromise<_Blob> convertToBlob(_Opciones opciones);
}

/// Vuelve a codificar la foto en WebP, que pesa bastante menos. Si el
/// navegador no puede, devuelve la original.
Future<Uint8List> aWebp(Uint8List foto) async {
  try {
    final mapa = await _crearMapa(_Blob([foto.toJS].toJS)).toDart;
    final lienzo = _Lienzo(mapa.width, mapa.height);
    lienzo.getContext('2d').drawImage(mapa, 0, 0);
    mapa.close();
    final salida = await lienzo
        .convertToBlob(_Opciones(type: 'image/webp', quality: .8))
        .toDart;
    // Hay navegadores que no saben escribir WebP y devuelven PNG.
    if (salida.type != 'image/webp') return foto;
    return (await salida.arrayBuffer().toDart).toDart.asUint8List();
  } catch (_) {
    return foto;
  }
}
