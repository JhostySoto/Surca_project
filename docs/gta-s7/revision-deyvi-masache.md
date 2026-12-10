# GTA S7 · Revisión de recursos de Deyvi Masache

Revisión de mi parte de [`docs/plan_recursos.md`](../plan_recursos.md): puntos 3 y 10, y el punto 9 en mis pantallas.

- **Rama:** `auditoria-s6-deyvi-masache`, con `main` (`c6e65e4`) importado en el commit `cd7068d`.
- **Estado al importar:** `flutter analyze` sin problemas y 173 pruebas en verde.
- **Alcance:** solo revisión. Las correcciones son de la GPE S7 y dependen de H7.
- **Pruebas:** hechas el 09/12/2026 en un emulador de Android 17 (1080 × 2400). Falta repetirlas en un teléfono físico.

## Resultado

| Punto | Plan | Revisión | Qué se agrega al plan |
|---|---|---|---|
| 3. Imágenes 2.0x y 3.0x | No cumple (H2) | **Confirmado** | El faltante real es 3.0x |
| 9. Textos en ARB | No cumple (H5), 65 textos | **Confirmado**, 78 textos | Faltaban archivos en el conteo |
| 10. Plurales, fechas y montos | No cumple (H6) | **Confirmado** | Dos copias más del formato de dinero y el plural de las unidades |

## Pruebas en Android

Ocho pantallas (detalle, carrito, confirmación, pedido enviado, pedidos, perfil, configuración y editar perfil), con un pedido completo en cada recorrido.

| Recorrido | Resultado |
|---|---|
| Español, claro | Textos, íconos y fotos se distinguen; el pedido llega a «Mis pedidos» |
| Español, oscuro | Igual. El tema se activa con el interruptor del perfil: la app no sigue el modo del teléfono, por decisión del grupo (`lib/theme/control_tema.dart`) |
| Inglés, claro | **No cumple:** todo sigue en español, incluidos fechas y montos |
| Español, accesibilidad | El botón atrás se anuncia como «Back» en detalle, carrito, configuración y editar perfil |
| Densidad 3.0x | El logo de la bienvenida se ve borroso al lado de las letras |

No hubo errores de Flutter ni cierres en el registro del emulador.

## Punto 3

- El logo mide 379 × 330 px y se dibuja a **188** px lógicos de ancho en la bienvenida y a **119** en el ingreso (teléfono de 360 × 800).
- En 2.0x necesita 376 px: alcanza. En 3.0x necesita **564** px: se estira 1,49 veces.
- En el repositorio no hay un original del logo suelto más grande que 379 px. Hay que pedirlo antes de exportar; ampliar el archivo actual no mejora la calidad.
- `lib/widgets/surca_logo.dart:28` precarga con `ImageConfiguration.empty`. Sin densidad, Flutter elige siempre la imagen base, así que al agregar 2.0x y 3.0x se precargaría la imagen equivocada. Hay que pasarle la densidad de la pantalla en el mismo cambio.
- Observación fuera del punto (son fotos, no interfaz): en el detalle la foto ocupa 312 px lógicos de ancho, 936 px en 3.0x. `mango.jpg` mide 335 y `papa.jpg` 500.

## Punto 10

| Qué | Dónde |
|---|---|
| Dinero a mano, ya en el plan | `lib/data/carrito.dart:67`, `lib/models/pedido.dart:72`, `lib/models/producto.dart:127` |
| Dinero a mano, **falta en el plan** | `lib/widgets/productor/pestana_estadisticas.dart:238`, `lib/widgets/productor/hoja_editar_producto.dart:41` |
| Sin separador de miles | `dinero(123450)` devuelve `$1234,50` |
| Fecha a mano | `lib/models/demanda.dart:84`; en mis pantallas, `lib/screens/pedidos_screen.dart:135` |
| Unidad sin plural | `lib/screens/pedidos_screen.dart:134` y `lib/screens/pedido_enviado_screen.dart:159`: «5 (libra)» |
| Plural fijo en la etiqueta para lectores de pantalla (catálogo, de Jhosty), **falta en el plan** | `lib/widgets/catalogo/fila_productores.dart:108` y `:180`: «1 productos» |
| Plural con condición | `lib/models/pedido.dart:85`; solo lo usa la pantalla de pedidos del productor |

**Cuidado al corregir:** `NumberFormat.currency` en español pone el símbolo al final. Comprobado con `intl`:

| Idioma | Formato normal | Con `customPattern: '¤#,##0.00'` | Fecha (`MMMd`) |
|---|---|---|---|
| es, es_EC | `1.234,50 $` | `$1.234,50` | 9 dic |
| en | `$1,234.50` | `$1,234.50` | Dec 9 |

## Punto 9: textos de mis pantallas

| Archivo | Textos |
|---|---:|
| `detalle_producto_screen.dart` | 14 |
| `carrito_screen.dart` | 13 |
| `pedido_enviado_screen.dart` | 6 |
| `pedidos_screen.dart` | 7 |
| `dialogo_pedido.dart` | 4 |
| `avance_pedido.dart` | 5 |
| `hoja_compartir.dart` | 7 |
| Perfil, modo oscuro, editar perfil y configuración | 22 |
| **Total** | **78** |

Aparte quedan los textos que viven en los modelos y usan varias pantallas: 4 estados del pedido, 12 categorías y 3 roles. Conviene decidir quién los pasa para no hacerlo dos veces.

Con el teléfono en español (`es_EC`) la app corre hoy en `en_US`, porque `MaterialApp` no declara idiomas (H7). El botón atrás se anuncia como «Back» en un lector de pantalla.

## Otros hallazgos

- `lib/widgets/comprobante_pedido.dart` no se usa en ninguna pantalla. Decidir si se conecta o se borra antes de traducir sus textos.
- Las correcciones de la GTA S6 de esta rama (`b055994`, fix #2, y `eef5c53`, fix #3) todavía no están en `main`.
