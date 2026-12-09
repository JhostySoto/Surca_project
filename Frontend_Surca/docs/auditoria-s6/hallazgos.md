# GTA S6: auditoría de Surca (borrador)

- Commit base ("antes"): `eced546`
- Rama: `auditoria-s6`
- Auditor IA de esta parte: Claude Sonnet 5.5 (Claude Code), sobre los archivos de Jhosty Soto
- Alcance: los 7 ejes con las búsquedas del paso 1; no se revisó línea por línea cada archivo

## Tabla de hallazgos (ordenada por severidad)

| Eje | Severidad | Clasificación | Evidencia | Causa | Corrección | Verificación | Responsable |
|---|---|---|---|---|---|---|---|
| 4 Navegación | Alta | Confirmado y corregido | `lib/main.dart:100-115`: las rutas privadas no revisaban la sesión. Una prueba sin sesión abrió Mi catálogo | El mapa `routes` construía la pantalla sin ninguna guarda | `lib/widgets/ruta_privada.dart` revisa sesión, activación y tipo de cuenta | `test/rutas_privadas_test.dart` (3 pruebas en verde). Falta captura en Chrome (`/#/mi-catalogo`) | Jhosty Soto |
| 5 Estado | Media | Confirmado | Paso 1, salida vacía en `08-eje5-provider.txt`; `lib/screens/perfil_productor_screen.dart:37` usa un singleton | No hay Provider: la sesión es global (`ServicioCuentas.instancia`) y carrito y favoritos pasan por constructores | `ChangeNotifier` para sesión y carrito con Provider | Pendiente (plan) | Por asignar |
| 4 Navegación | Media | Confirmado | `06-eje4-navegacion.txt`: 42 líneas con `Navigator` o `MaterialPageRoute` | No se usa go_router | `router.dart` único con `redirect` y `refreshListenable` | Pendiente (plan) | Por asignar |
| 3 Arquitectura | Media | Confirmado | `lib/screens/perfil_productor_screen.dart:30-37` filtra productos y consulta el almacén dentro de la vista | No hay view model ni repositorio inyectado | `PerfilProductorViewModel` que reciba el repositorio por constructor | Pendiente (plan) | Jhosty Soto |
| 6 Pruebas | Media | Confirmado | Ninguna prueba usa un view model (hay 123 pruebas, de widgets y de servicios) | No existen view models | Crear el del punto anterior y probarlo con un repositorio falso | Pendiente (plan) | Jhosty Soto |
| 1 Tema | Media | Confirmado en código; falta teléfono | `lib/screens/datos_productor_screen.dart:120,129` usa `SurcaColors`; 112 líneas con `fontSize:` fuera de `lib/tema/` | Quedan estilos del tema anterior y tamaños escritos a mano | `Theme.of(context).colorScheme` y `textTheme` | Pendiente: claro, oscuro y letra al máximo | Jhosty Soto |
| 2 Adaptable | Media | Por confirmar en tableta | Solo 5 pantallas usan `AnchoMaximo`; pedidos, carrito, demanda y mi catálogo no | Se perdió el ancho máximo al fusionar ramas | Envolver el cuerpo en `AnchoMaximo` | Pendiente: emulador de tableta | Por asignar |
| 7 Datos sensibles | Baja | Exageración | `lib/data/cuentas_prueba.dart` tiene contraseñas de prueba en texto | Son cuentas locales de desarrollo, protegidas con `kDebugMode` (`servicio_cuentas.dart:250`) | Opcional: sacarlas del repositorio | Se buscó en `libapp.so` del APK profile: las contraseñas y el correo de prueba **no** están (un texto normal de la app sí) | Jhosty Soto |
| 7 Datos sensibles | - | Falso positivo | `10-eje7-secretos.txt`: líneas de `nube_firestore.dart` | El grep encuentra la palabra `password` en códigos de error y nombres de métodos de Firebase; no hay ningún valor | Ninguna | Lectura de las líneas | Jhosty Soto |
| 2 Adaptable | - | Falso positivo | `lib/widgets/marco_telefono.dart:16`: `MediaQuery.of` | Ese widget copia y modifica todos los datos de `MediaQuery`; `sizeOf` no sirve ahí | Ninguna | Lectura del código | Por asignar |
| 1 Tema | - | Falso positivo | `lib/widgets/cesta_alimentos.dart:254`: `Colors.white` | Es un brillo dentro de una ilustración dibujada, no texto sobre una superficie del tema | Ninguna | Falta captura en claro y oscuro | Por asignar |
| 3 Arquitectura | - | Cumple | `05-eje3-arquitectura.txt`: Firestore solo aparece en `lib/data/nube/` | La pantalla no habla con Firebase | Ninguna | Salida del grep | - |

## Antes y después (paso 7)

| Medida | Antes (`eced546`) | Después |
|---|---|---|
| `flutter analyze` | 0 problemas | 0 problemas |
| `flutter test` | 123 en verde | 126 en verde |
| Rutas privadas sin guarda | 5 | 0 |

## Plan para lo no corregido (a más tardar semana 10)

| Defecto | Responsable | Semana |
|---|---|---|
| Provider para sesión y carrito | Por asignar | 8 |
| go_router con `redirect` | Por asignar | 8 |
| View model del perfil del productor y su prueba | Jhosty Soto | 8 |
| Estilos desde el tema | Cada quien en sus archivos | 9 |
| Ancho máximo en tableta | Por asignar | 9 |

## Falta hacer

- Pruebas en el teléfono: claro y oscuro, horizontal, letra al máximo, tableta o pantalla dividida, modo avión, cerrar sesión y atrás.
- Auditoría de Félix y Deyvi sobre sus archivos.
- Capturas antes y después, issues, pull request y PDF.

## Nota del autor

Además de la auditoría, usé IA (Claude Code) para correr los comandos, redactar este borrador y escribir la guarda de rutas y sus pruebas.
