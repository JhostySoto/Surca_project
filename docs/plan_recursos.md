# Surca: plan de recursos (GTA S7)

Borrador del 08/12/2026, pendiente del visto bueno del equipo. Revisión hecha sobre el código de `Frontend_Surca` (rama `jhosty-soto`, commit `51f780f`). Las pruebas en teléfono (claro, oscuro y en inglés) **están pendientes**.

## Quién revisa qué

| Integrante | Pantallas | Puntos de la lista | Textos en el código |
|---|---|---|---:|
| Jhosty Soto | Catálogo y categorías, administrador, piezas comunes | 1, 2, 4, 6, 11 | 61 |
| Deyvi Masache | Detalle, carrito, pedido enviado, pedidos, perfil del comprador y configuración | 3, 10 | 65 |
| Félix Rodas | Productor, publicar, demanda, ingreso y bienvenida | 5, 7, 8, 12 | 117 |

El punto 9 lo aporta cada uno en sus pantallas.

## Lista de 12 puntos

| # | Punto | Resultado | Evidencia |
|---|---|---|---|
| 1 | Cada carpeta de assets está declarada | Cumple | `pubspec.yaml:67-69` (`logo_surca.png`, `logo/`, `productos/`) y la fuente en `pubspec.yaml:71-76` |
| 2 | Rutas de assets en una clase de constantes | **No cumple** | H1 |
| 3 | PNG de interfaz con 2.0x y 3.0x, o vectores | **No cumple** | H2 |
| 4 | Ninguna foto más grande de lo necesario | Cumple | La mayor mide 800 × 800 (`huevos.jpg`, `platano.jpg`) |
| 5 | El logotipo se ve en claro y oscuro | Cumple en código; falta captura | Va sobre un círculo crema propio (`lib/widgets/logo_en_circulo.dart:31`) y la bienvenida y el ingreso usan siempre el tema claro (`lib/main.dart:102` y `:106`) |
| 6 | No hay assets declarados sin usar | Cumple | `logo_surca.png` y las 14 piezas se usan en `lib/widgets/surca_logo.dart`; las 5 fotos en `lib/data/productos_ejemplo.dart` |
| 7 | Fuente empaquetada, un archivo por peso del tema | **No cumple** | H3 |
| 8 | La fuente se aplica desde el tema | **No cumple** | H4 |
| 9 | Textos visibles en un ARB | **No cumple** | H5 |
| 10 | Plurales y formato de fechas y montos | **No cumple** | H6 |
| 11 | Delegados e idiomas, español primero | **No cumple** | H7 |
| 12 | Ícono propio | Cumple; falta captura | Ícono adaptable con la canasta de Surca (`android/app/src/main/res/mipmap-*/ic_launcher*.png`) |

## Hallazgos y correcciones

| # | Evidencia | Causa | Corrección | Prioridad y por qué | Responsable |
|---|---|---|---|---|---|
| H1 (punto 2) | `lib/data/productos_ejemplo.dart:10`, `lib/widgets/surca_logo.dart:15` y `:94`, `lib/data/api_simulada.dart:416-422` | Cada archivo escribe su ruta | Crear `lib/recursos/rutas.dart` con las constantes y usarlas en esos tres archivos | Baja: es orden y mantenimiento | Jhosty |
| H2 (punto 3) | `assets/images/` no tiene carpetas `2.0x` ni `3.0x`; las piezas del logo miden 379 × 330 | Se exportó un solo tamaño | Exportar el logo y sus piezas en 2.0x y 3.0x desde el original, o rehacerlos como vector | Media: baja la calidad en pantallas densas | Deyvi |
| H3 (punto 7) | `pubspec.yaml:73-76` solo declara NotoSerif 700; `lib/tema/tema_app.dart:103` usa pesos 600 y 700 sin familia | Solo se empaquetó la letra de los títulos; el resto usa la del sistema | Decidir la fuente de la app, agregar sus archivos con `weight` 400, 600 y 700 en `pubspec.yaml` y declararla en `tema_app.dart` | Media: la app cambia de aspecto según el teléfono | Félix |
| H4 (punto 8) | `fontFamily: 'NotoSerif'` en 8 archivos, por ejemplo `lib/screens/welcome_screen.dart:361` | El estilo se escribe en cada `Text` | Definir el estilo de título en `textTheme` de `tema_app.dart` y quitar las 8 repeticiones | Media: cambiar la letra obliga a tocar muchos archivos | Félix |
| H5 (punto 9) | Unos 243 textos en pantallas y widgets (tabla de abajo), por ejemplo `lib/screens/welcome_screen.dart:222` (`'Iniciar'`) | No se configuró la localización | Mover cada texto a `lib/l10n/app_es.arb` y `app_en.arb`, y leerlos con `AppLocalizations` | **Alta**: impide tener otro idioma | Cada uno en sus pantallas |
| H6 (punto 10) | Montos a mano en `lib/models/pedido.dart:72`, `lib/data/carrito.dart:67` y `lib/models/producto.dart:127`; plural en `pedido.dart:85`; fechas en `lib/models/demanda.dart:84` | Se arman cadenas con `toStringAsFixed` y condiciones | Usar `NumberFormat` y `DateFormat` de `intl`, y mensajes `plural` en el ARB | Media: en español se ve bien, falla al cambiar de idioma | Deyvi |
| H7 (punto 11) | `lib/main.dart:85-96`: `MaterialApp` sin `localizationsDelegates` ni `supportedLocales` | No se configuró la localización | Agregar `flutter_localizations` e `intl`, `generate: true`, crear `l10n.yaml` con `preferred-supported-locales: [es]` y pasar delegados e idiomas a `MaterialApp` | **Alta**: sin esto no funciona ningún ARB | Jhosty |

No usar `package:flutter_gen`: fue retirado. El código generado se importa desde `lib/l10n/`.

## Textos en el código, por pantalla

Conteo automático aproximado (textos escritos junto a `Text`, `tooltip`, `label`, títulos y mensajes). Cada responsable debe confirmarlo en sus archivos.

| Responsable | Pantalla o grupo | Textos |
|---|---|---:|
| Jhosty | Catálogo y categorías | 23 |
| Jhosty | Administrador | 28 |
| Jhosty | Piezas comunes (carga, salida, logo) | 10 |
| Deyvi | Detalle, carrito, pedido enviado y pedidos | 43 |
| Deyvi | Perfil del comprador y configuración | 22 |
| Félix | Productor, publicar y demanda | 88 |
| Félix | Ingreso y bienvenida | 29 |
| | **Total** | **243** |

## GPE S7: qué corrige cada uno el jueves

| Integrante | Corrección de prioridad alta | Pantalla | Orden |
|---|---|---|---|
| Jhosty Soto | H7 (base de idiomas) y H5 en el catálogo | Catálogo | Primero: los demás dependen de H7 |
| Deyvi Masache | H5 en carrito y pedidos, con plurales | Carrito y pedidos | Después de H7 |
| Félix Rodas | H5 en bienvenida e ingreso | Bienvenida e ingreso | Después de H7 |

## Tamaño de la app

Medido el 08/12/2026 con:

```powershell
flutter build apk --analyze-size --target-platform android-arm64
```

```
app-release.apk (total compressed)          21 MB
  assets/flutter_assets                    929 KB
  classes.dex                                2 MB
  lib/arm64-v8a                             18 MB
    Dart AOT (descomprimido)                 7 MB
      package:flutter                        3 MB
      package:surca                        590 KB
```

APK: 22 456 301 bytes (21,4 MB). Casi todo son las librerías nativas. Los assets propios de la app pesan **703 KB** (cerca del 3 %): fuente 135 KB, `logo_surca.png` 132 KB y las dos fotos mayores 192 KB.

**Mejora propuesta:** convertir a WebP las 5 fotos y `logo_surca.png`. Probado sin cambiar los archivos:

| Archivo | Hoy (bytes) | En WebP (bytes) |
|---|---:|---:|
| `huevos.jpg` | 99 832 | 44 156 |
| `platano.jpg` | 96 363 | 39 726 |
| `queso.jpg` | 35 936 | 22 076 |
| `papa.jpg` | 31 285 | 16 142 |
| `mango.jpg` | 23 136 | 12 250 |
| `logo_surca.png` | 135 600 | 27 960 |
| **Total** | **422 152** | **162 310** |

Ahorro: **254 KB**, un 36 % de los assets propios y cerca del 1 % del APK. Calidad usada: 80 en las fotos y 90 en el logo; hay que revisar el resultado a la vista antes de reemplazarlos.

## Indicador de escalabilidad

Archivos que habría que tocar.

| Cambio | Hoy | Después | Explicación |
|---|---:|---:|---|
| (a) Logotipo | 26 | 17 | Hoy: `logo_surca.png`, 14 piezas, 10 íconos de Android y la copia de `hosting/`. Después: los íconos se generan desde una sola imagen (por ejemplo con `flutter_launcher_icons`) |
| (b) Tipografía | 10 | 3 | Hoy: el archivo de la fuente, `pubspec.yaml` y 8 archivos con `fontFamily`. Después: la fuente, `pubspec.yaml` y `tema_app.dart` |
| (c) Texto del botón principal («Iniciar») | 8 | 1 | Hoy: `welcome_screen.dart` y 7 archivos de pruebas que buscan ese texto. Después: `app_es.arb`, si las pruebas dejan de buscar el texto literal (y un ARB más por cada idioma) |

La generación de íconos del punto (a) es una propuesta adicional; no corresponde a ningún "no cumple".
