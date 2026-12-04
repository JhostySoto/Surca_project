# Auditoría con IA de solo lectura: parte de Félix Rodas

- **IA y modelo:** Claude Opus 5.5 (`claude-opus-5-5`), con el prompt de la guía y la regla de no modificar archivos.
- **Rama y punto de partida:** `auditoria-s6-felix-rodas`, creada desde `main` en el commit `1987f8b`.
- **Archivos auditados (mi parte):** `login_screen.dart`, `welcome_screen.dart`, `mi_catalogo_screen.dart`, `publicar_producto_screen.dart`, `demanda_screen.dart`, `editar_perfil_screen.dart` y `configuracion_screen.dart` en `lib/screens/`; `pestana_perfil.dart`, `resultado_demanda.dart`, `acceso_prediccion.dart`, `formulario_ingreso.dart`, `formulario_registro.dart`, `formulario_cuenta.dart`, `recuperar_contrasena.dart`, `selector_acceso.dart`, `cabecera_acceso.dart`, `confirmar_salida.dart` y `opcion_modo_oscuro.dart` en `lib/widgets/`.
- **Alcance:** se revisaron completos los 18 archivos. Las ilustraciones (`fondo_campo.dart`, `plantas.dart` y similares) no son de mi parte y no se revisaron.

## 1) Hallazgos de la IA (sin verificar)

| # | Eje | Severidad | Archivo y línea | Qué está mal y por qué | Cómo corregirlo | Confianza y cómo comprobarlo |
|---|---|---|---|---|---|---|
| IA-1 | 2. Adaptable | Alta | `publicar_producto_screen.dart:737-739` | `_BotonPaso` va dentro de un `SizedBox(height: 60)`. Con la letra al 200 %, «Publicar producto» ocupa dos líneas (unos 90 px) y el alto fijo corta la segunda. | Cambiar el `SizedBox` por un `ConstrainedBox(minHeight: 60)` y dar relleno vertical al botón para que crezca con la letra. | Alta. Abrir el paso 2 de Publicar con la letra al máximo y mirar el botón. |
| IA-2 | 3. Arquitectura / 5. Estado | Media | `demanda_screen.dart:29` y `mi_catalogo_screen.dart:109` | Predicción crea su propia `ApiSimulada` y Mi catálogo la abre sin pasarle la suya. El modo elegido en Mi catálogo (por ejemplo «Error de conexión») no llega a Predicción. | Pasar la API de Mi catálogo a Predicción y quitar la creación dentro de la pantalla. | Alta. Elegir «Error de conexión» en Mi catálogo y abrir Predicción. |
| IA-3 | 2. Adaptable | Alta | `resultado_demanda.dart:268` | Las cantidades de la gráfica están en columnas estrechas sin `FittedBox`. Con la letra al 200 % un número como «48» podría partirse en dos líneas, como pasó en el carrito. | Envolver el número en `FittedBox` o fijar `maxLines: 1`. | Media. Abrir Predicción con la letra al 200 % en un teléfono de 360 px de ancho. |
| IA-4 | 3. Arquitectura | Media | `demanda_screen.dart:32-37` | La vista arma la lista de productos (ejemplos más los del productor) leyendo la sesión global: es lógica de datos dentro del widget. | Moverla a un view model que reciba el repositorio. | Alta. Leer las líneas. |
| IA-5 | 3. Arquitectura / 5. Estado | Media | `editar_perfil_screen.dart:46` | La pantalla llama directo a `ServicioCuentas.instancia`, una sesión global, en lugar de recibir quien guarde el perfil. | Un `ChangeNotifier` de sesión con Provider, o recibir el servicio por el constructor. | Alta. Leer la línea. |
| IA-6 | 4. Navegación | Media | 15 líneas en mis archivos | Se navega con `Navigator` y `MaterialPageRoute`. No hay `go_router`, `redirect` ni `errorBuilder`. | `router.dart` del grupo con rutas constantes y `redirect`. | Alta. Salida del grep. |
| IA-7 | 6. Pruebas | Media | — | No hay ningún view model, así que no existe una prueba de view model con repositorio falso para mis pantallas. | Crear `DemandaViewModel` con un repositorio falso y su prueba. | Alta. Buscar `ViewModel` en `lib/` y `test/`. |
| IA-8 | 1. Tema | Baja | 54 líneas con `fontSize:` en mis archivos | Los tamaños de letra están escritos a mano en lugar de salir de `textTheme`. | Usar los estilos del tema (`titleLarge`, `bodyLarge`, etc.). | Alta. Salida del grep. |
| IA-9 | 1. Tema | Baja | `cabecera_acceso.dart:258, 308, 313, 318` | Quedan cuatro `Color(0x…)` escritos a mano. | Moverlos a `ColoresMarca` en `tema_app.dart`. | Alta. Salida del grep. |
| IA-10 | 3. Arquitectura | Baja | `publicar_producto_screen.dart` (767 líneas), `cabecera_acceso.dart` (404) y `welcome_screen.dart` (385) | Archivos de más de 250 líneas suelen mezclar interfaz, lógica y datos. | Dividirlos en widgets más pequeños. | Media. Revisar qué mezcla cada archivo. |
| IA-11 | 7. Datos sensibles | Alta | `formulario_ingreso.dart:26`, `formulario_registro.dart:28` | Aparece `contrasena` en el código, posible contraseña escrita. | Quitarla del código. | Baja. Leer las líneas. |

## 2) Defectos frente a preferencias (según la IA)

- **Defectos:** IA-1, IA-2, IA-4, IA-5, IA-6 e IA-7.
- **Preferencias:** IA-8, IA-9 e IA-10.
- **Por confirmar:** IA-3 e IA-11.

## 3) Plan que propuso la IA (un commit pequeño por defecto)

1. `fix`: botón de Publicar que crece con la letra (IA-1).
2. `fix`: Predicción recibe la API de Mi catálogo (IA-2).
3. Plan: `DemandaViewModel` con repositorio falso y su prueba (IA-4 e IA-7).
4. Plan del grupo: sesión con Provider (IA-5) y `go_router` (IA-6).
