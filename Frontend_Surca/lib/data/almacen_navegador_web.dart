import 'dart:js_interop';

@JS('localStorage')
external _Almacen get _almacen;

extension type _Almacen._(JSObject _) implements JSObject {
  external JSString? getItem(JSString clave);
  external void setItem(JSString clave, JSString valor);
  external void removeItem(JSString clave);
}

// Si el navegador bloquea el almacenamiento, la app sigue funcionando sin
// recordar nada.

String? leerDelNavegador(String clave) {
  try {
    return _almacen.getItem(clave.toJS)?.toDart;
  } catch (_) {
    return null;
  }
}

void guardarEnElNavegador(String clave, String valor) {
  try {
    _almacen.setItem(clave.toJS, valor.toJS);
  } catch (_) {}
}

void borrarDelNavegador(String clave) {
  try {
    _almacen.removeItem(clave.toJS);
  } catch (_) {}
}
