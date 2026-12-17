// Guarda pequeños datos en el navegador (localStorage). Solo en la web; en el
// teléfono no hace nada, porque ahí no hay cookies.
export 'almacen_navegador_nulo.dart'
    if (dart.library.js_interop) 'almacen_navegador_web.dart';
