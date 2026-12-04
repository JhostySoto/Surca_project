# Paso 2 · Auditoría IA de solo lectura (Deyvi Masache)

- **IA y modelo:** Claude Opus 5.5 (`claude-opus-5-5`), en Claude Code con acceso al repositorio.
- **Regla:** solo lectura. No modificó archivos en este paso (`git status` limpio después del análisis).
- **Commit auditado ("antes"):** `1987f8b` de `main`, rama `auditoria-s6-deyvi-masache`.
- **Archivos auditados (mi parte):** `lib/screens/detalle_producto_screen.dart`, `lib/screens/carrito_screen.dart`, `lib/screens/pedido_enviado_screen.dart`, `lib/screens/pedidos_screen.dart`, `lib/widgets/dialogo_pedido.dart`.
- **Alcance:** se leyeron completos los 5 archivos. Del resto del proyecto solo se revisó lo que esos archivos usan (`catalogo_screen.dart` donde los abre, `api_simulada.dart`, `main.dart`). No se auditó el resto de pantallas.

Este es el reporte tal como lo entregó la IA, **antes de verificarlo**. La verificación (paso 3) está en `verificacion.md`.

## 1) Hallazgos

| # | Eje | Severidad | Archivo y línea | Qué está mal y por qué | Cómo corregirlo | Confianza · cómo comprobarlo |
|---|---|---|---|---|---|---|
| IA-1 | 2. Adaptable | Alta | `detalle_producto_screen.dart:302-309` | La cantidad está en `SizedBox(width: 64)` con `headlineMedium`. Con la letra del sistema al 200 % y 10 o más unidades el número no cabe y se parte en dos líneas. | Quitar el ancho fijo: `ConstrainedBox(minWidth: 64)` + `maxLines: 1`. | Media. Subir la letra al máximo y sumar hasta 12 unidades. |
| IA-2 | 2. Adaptable | Alta | `carrito_screen.dart:283-292` | Mismo problema con `SizedBox(width: 22)` en la cantidad de cada línea del carrito. | Igual que IA-1, con `minWidth: 22`. | Media. Carrito con 12 unidades y letra al 200 %. |
| IA-3 | 3. Arquitectura | Alta | `detalle_producto_screen.dart:31` | `widget.api ?? ApiSimulada()`: la vista crea su propio servicio. El catálogo lo abre sin pasarle la API (`catalogo_screen.dart:166`), así que si el catálogo está en "Error de conexión" el detalle igual enviaría el pedido (falla en la prueba de modo avión). | Hacer `api` obligatorio en el constructor y pasarla desde el catálogo. | Media. Elegir "Error de conexión" en el catálogo, abrir un producto y pedir. |
| IA-4 | 3. Arquitectura | Media | `pedidos_screen.dart:27` | Igual que IA-3: la pantalla crea `ApiSimulada()` cuando la abren por la ruta `/pedidos` (`main.dart:103`). | Recibir la API por el constructor. | Alta (se ve en el código). |
| IA-5 | 3. Arquitectura | Media | `detalle_producto_screen.dart:87-120`, `carrito_screen.dart:97-133` | La lógica de negocio vive en el `State`: llamar a la API, claves de idempotencia, quitar del carrito lo enviado y manejar errores. No hay view model que se pueda probar sin la interfaz. | Sacar `_hacerPedido` y `_pedir` a un `PedidoViewModel extends ChangeNotifier` que reciba un repositorio por constructor. | Alta. |
| IA-6 | 3. Arquitectura | Media | `detalle_producto_screen.dart` (386 líneas), `carrito_screen.dart` (328) | Archivos de más de 250 líneas que mezclan interfaz y lógica. | Separar `_datos`, `_tarjetaOpcion` y `_linea` en widgets propios. | Alta (`wc -l`). |
| IA-7 | 4. Navegación | Media | `detalle_producto_screen.dart:112-119`, `carrito_screen.dart:128-132` | `Navigator.push` + `MaterialPageRoute` y `pushNamed`; el proyecto no usa go_router ni tiene `router.dart`. | Migrar a go_router con un `router.dart` único (tarea de grupo). | Alta (grep paso 1: 42 líneas en el proyecto). |
| IA-8 | 4. Navegación | Media | `detalle_producto_screen.dart:130-135` | `PopScope(canPop: false)` bloquea el gesto atrás del sistema: la persona podría quedar atrapada en el detalle. | Usar `canPop: true` y devolver el resultado de otra forma. | Baja. Probar el gesto atrás en el teléfono. |
| IA-9 | 5. Estado | Media | `carrito_screen.dart:85-88` | El `Carrito` (ChangeNotifier) y la API se pasan a mano por constructores (prop drilling) en lugar de Provider. | Registrar `Carrito` con `ChangeNotifierProvider` y leerlo con `context.watch`/`read`. | Media. |
| IA-10 | 6. Pruebas | Media | (todo el proyecto) | No existe un view model, así que no hay prueba de view model con repositorio falso. | Después de IA-5, probar el view model con un repositorio falso. | Alta. |
| IA-11 | 1. Tema | Baja | 23 líneas, p. ej. `pedido_enviado_screen.dart:101`, `dialogo_pedido.dart:76,91` | `fontSize` escrito a mano; en tres lugares `TextStyle(fontSize: 18)` sin partir de `textTheme`. | Usar el estilo del tema (`textTheme.titleMedium`) y quitar el tamaño fijo. | Alta (grep paso 1). |
| IA-12 | 1. Tema | Media | `pedidos_screen.dart:123-125` | La etiqueta del estado usa `secondary` con 15 % de opacidad como fondo; en oscuro podría no contrastar con el texto del `Chip`. | Usar `secondaryContainer`/`onSecondaryContainer`. | Baja. Medir el contraste en oscuro. |
| IA-13 | 7. Datos sensibles | — | mis 5 archivos | Sin claves, contraseñas ni tokens. | — | Alta (grep del paso 1 vacío en mis archivos). |

## 2) Defectos y preferencias

- **Defectos:** IA-1, IA-2, IA-3, IA-4, IA-5, IA-7, IA-10, IA-11.
- **A confirmar:** IA-8, IA-12.
- **Preferencias:** IA-6, IA-9.

## 3) Plan de corrección (un commit por defecto, por severidad)

1. IA-1 y IA-2 · cantidad legible con la letra al 200 % (detalle y carrito).
2. IA-3 · el detalle recibe la API por constructor.
3. IA-4 · mis pedidos recibe la API por constructor.
4. IA-5 + IA-10 · view model de pedidos con repositorio falso y su prueba.
5. IA-11 · textos del diálogo y de pedido enviado desde `textTheme`.
6. IA-7 · go_router (grupo, semana 10).
