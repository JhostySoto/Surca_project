# Pasos 3 a 7 · Verificación, correcciones y nueva medición (Deyvi Masache)

Rama: `auditoria-s6-deyvi-masache` · antes: `1987f8b` · después: `eef5c53`.

## Paso 3 · Clasificación de los hallazgos de la IA

| Hallazgo IA | Clasificación | Cómo se comprobó |
|---|---|---|
| IA-1 · cantidad del detalle con ancho fijo 64 | **Confirmado** | Prueba «detalle con 12 unidades» (letra 2.0): el texto necesita más ancho del que tiene. En el navegador con la letra al 200 % el "10" pisa los botones − y + (`capturas/antes_detalle_cantidad_letra200.jpg`). |
| IA-2 · cantidad del carrito con ancho fijo 22 | **Confirmado** | Prueba «carrito con 12 unidades». En pantalla el "12" se parte en "1" y "2" (`capturas/antes_carrito_cantidad_letra200.jpg`). |
| IA-3 · el detalle crea su propia `ApiSimulada` | **Confirmado, pero exagerado** | El código es tal cual (`detalle_producto_screen.dart:31`, `catalogo_screen.dart:166`). La consecuencia que dio la IA es falsa: si el catálogo está en "Error de conexión" no muestra productos, así que no se puede abrir el detalle. Además la API es simulada y no usa la red, así que el modo avión real no la afecta. Se reclasifica de Alta a **Media** (defecto de arquitectura, sin fallo visible). |
| IA-4 · `PedidosScreen` crea su `ApiSimulada` por la ruta `/pedidos` | Confirmado (Media) | `pedidos_screen.dart:27` y `main.dart:103`. Queda en el plan. |
| IA-5 · lógica de pedidos dentro del `State` | Confirmado (Media) | `_hacerPedido` y `_pedir`. Issue #4. |
| IA-6 · archivos de más de 250 líneas | Preferencia | 386 y 328 líneas (`antes/09_archivos_grandes_mis_archivos.txt`). Se atiende junto con #4. |
| IA-7 · `Navigator.push` y no hay go_router | Confirmado (Media) | Grep del paso 1: 42 líneas en el proyecto y 10 en mis archivos. Issue #5. |
| IA-8 · `PopScope(canPop: false)` atrapa a la persona | **Falso positivo** | Prueba «el gesto atrás del sistema cierra el detalle y devuelve el producto». `canPop: false` solo intercepta el retroceso para hacer `pop(_producto)`; la flecha y el gesto sí salen. |
| IA-9 · prop drilling del `Carrito` | **Falso positivo / exageración** | El `Carrito` baja un solo nivel (catálogo → carrito); la guía habla de 3 o más constructores. Es una preferencia hasta que haya Provider. |
| IA-10 · no hay prueba de view model | Confirmado (Media) | No existe ningún view model en `lib/`. Issue #4. |
| IA-11 · `fontSize` escrito a mano | Confirmado (Baja) | 23 líneas en mis archivos (`antes/03_eje1_colores_estilos_mis_archivos.txt`). Todas parten de `textTheme` salvo 3 `TextStyle(fontSize: 18)`. |
| IA-12 · contraste de la etiqueta del estado en oscuro | **Falso positivo** | Prueba «rechazado y enviado se leen en oscuro»: contraste de 7.00 y 6.15 en oscuro, y de 7.46 y 7.08 en claro (mínimo 4.5). |
| IA-13 · datos sensibles en mis archivos | Cumple | Grep del eje 7 vacío en mis archivos. |

Grep del eje 7 en todo `lib/`: las 7 líneas son **falsos positivos del grep** (códigos de error `'weak-password'`, `'wrong-password'` y el parámetro `password:` de Firebase Auth en `nube_firestore.dart`). Al revés, el grep **no encuentra** las contraseñas de prueba de `lib/data/cuentas_prueba.dart` porque el campo se llama `contrasena`: queda anotado para el grupo.

## Paso 4 · Mis filas para la tabla del grupo (por severidad)

| Eje | Evidencia | Causa en el código | Corrección | Verificación | Responsable |
|---|---|---|---|---|---|
| 2. Adaptable (Alta) | Captura: "12" partido en el carrito; "10" pisando botones en el detalle | `SizedBox(width: 22)` y `SizedBox(width: 64)` alrededor de la cantidad | `ConstrainedBox(minWidth)` + `maxLines: 1` (commit `b055994`, fix #2) | Grupo «Eje 2: la cantidad se lee entera» en verde; captura después | Deyvi Masache |
| 3. Arquitectura (Media) | `detalle_producto_screen.dart:31` `widget.api ?? ApiSimulada()` | La vista crea su servicio; el catálogo no se lo pasa | `api` obligatoria; el catálogo pasa `_api` (commit `eef5c53`, fix #3) | Prueba «el catálogo le pasa al detalle su misma API» | Deyvi Masache |
| 3 y 6. Arquitectura/Pruebas (Media) | `_hacerPedido` y `_pedir` en el `State` | Sin view model | Plan: `PedidoViewModel` + repositorio falso (issue #4) | Pendiente, semana 8 | Deyvi Masache |
| 4. Navegación (Media) | Grep: 10 usos en mis archivos | Sin go_router | Plan del grupo (issue #5) | Pendiente, semana 10 | Grupo |
| 1. Tema (Baja) | 23 `fontSize:` en mis archivos | Tamaños escritos a mano | Plan: usar el estilo del tema | Pendiente, semana 9 | Deyvi Masache |
| 1. Tema (cumple) | Prueba de contraste de la etiqueta: ≥ 6.15 | — | — | Prueba en verde | Deyvi Masache |
| 5. Estado (cumple/no aplica) | Grep `context.watch|read|Provider.of`: 0 líneas | El proyecto no usa Provider | — | Salida vacía del grep | Grupo |
| 7. Datos sensibles (cumple) | Grep del eje 7: 0 líneas en mis archivos | — | — | Salida vacía | Deyvi Masache |

## Paso 7 · Antes y después

| Medida | Antes (`1987f8b`) | Después (`eef5c53`) |
|---|---|---|
| `flutter analyze` | 0 problemas | 0 problemas |
| `flutter test` | 125 pruebas, todas en verde | 140 pruebas, todas en verde (15 nuevas de la auditoría) |
| Grep eje 1 (mis archivos) | 23 líneas | 23 líneas |
| Grep eje 4 (mis archivos) | 10 líneas | 10 líneas |
| Anchos fijos en la cantidad (`SizedBox(width: 22/64)`) | 2 | 0 |
| Pantallas que crean su propia `ApiSimulada` (detalle) | 1 | 0 |

Los grep de la guía no cambian porque mis dos correcciones no tocan colores, `fontSize` ni navegación; por eso se agregan dos medidas propias de lo que se corrigió.

## Plan para lo que no se corrigió

| Issue | Qué | Quién | Semana |
|---|---|---|---|
| #4 | View model de pedidos con repositorio falso y su prueba; separar los archivos de más de 250 líneas | Deyvi Masache | 8 |
| — | `PedidosScreen` recibe la API por constructor (IA-4) | Deyvi Masache | 8 |
| — | Textos de mis pantallas sin `fontSize` escrito a mano (IA-11) | Deyvi Masache | 9 |
| #5 | go_router con `router.dart`, `redirect` y `errorBuilder` | Grupo | 10 |
