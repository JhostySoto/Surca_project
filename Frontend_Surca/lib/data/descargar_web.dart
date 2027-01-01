import 'dart:js_interop';

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> partes, _Opciones opciones);
}

extension type _Opciones._(JSObject _) implements JSObject {
  external factory _Opciones({String type});
}

@JS('URL.createObjectURL')
external String _crearDireccion(_Blob blob);

@JS('URL.revokeObjectURL')
external void _soltarDireccion(String direccion);

extension type _Enlace._(JSObject _) implements JSObject {
  external set href(String valor);
  external set download(String valor);
  external void click();
}

@JS('document.createElement')
external _Enlace _crearElemento(String etiqueta);

bool descargarCsv(String nombre, String contenido) {
  final direccion = _crearDireccion(
    _Blob([contenido.toJS].toJS, _Opciones(type: 'text/csv;charset=utf-8')),
  );
  _crearElemento('a')
    ..href = direccion
    ..download = nombre
    ..click();
  _soltarDireccion(direccion);
  return true;
}
