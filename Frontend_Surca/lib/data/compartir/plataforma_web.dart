import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window.open')
external JSAny? _abrirVentana(String url, String destino, String opciones);

@JS('navigator')
external _Navegador get _navegador;

extension type _Navegador(JSObject _) implements JSObject {
  external JSPromise<JSAny?> share(_Datos datos);
}

extension type _Datos._(JSObject _) implements JSObject {
  external factory _Datos({String title, String text});
}

const puedeAbrir = true;

bool get hayMenu => _navegador.has('share');

void abrir(Uri enlace) {
  // El correo se abre sin crear una pestaña vacía.
  final destino = enlace.scheme == 'mailto' ? '_self' : '_blank';
  _abrirVentana(enlace.toString(), destino, 'noopener,noreferrer');
}

Future<bool> abrirMenu(String texto) async {
  try {
    await _navegador.share(_Datos(title: 'Surca', text: texto)).toDart;
    return true;
  } catch (e) {
    // Cerrar el menú sin elegir nada no es un error.
    return e.toString().contains('AbortError');
  }
}
