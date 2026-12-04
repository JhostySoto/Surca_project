# Verificación de los hallazgos: parte de Félix Rodas (paso 3)

Cada hallazgo de la IA (`ia-auditoria.md`) se comprobó abriendo el archivo en la línea indicada y con una prueba que dibuja la pantalla real como un teléfono de 412 x 915, o de 360 px de ancho, con la letra al 200 % y la fuente Roboto. Las capturas de esas pruebas están en `capturas/` (antes y después). Las pruebas que quedan en el proyecto están en `Frontend_Surca/test/auditoria_felix_test.dart`.

## Clasificación

| Hallazgo | Clasificación | Severidad final | Evidencia |
|---|---|---|---|
| IA-1: el botón «Publicar producto» tiene alto fijo y corta el texto con la letra al 200 % | **Confirmado, con exageración** | Alta | En un teléfono de 412 px el texto cabe en una línea y se ve entero (`antes_publicar_letra_200.png`), así que no falla en todos los teléfonos. En uno de 360 px solo se lee «Publicar» y «producto» queda cortado (`antes_publicar_letra_200_360px.png`). |
| Nuevo (V-1): la tarjeta de cada semana de Predicción se desborda con la letra al 200 % | **Confirmado.** No lo vio la IA, salió al verificar IA-3 | Alta | La prueba de la gráfica falló con «A RenderFlex overflowed by 21 pixels on the right» (`resultado_demanda.dart:193`). En la captura se ve la franja amarilla y negra, y «Semana normal» queda tapada por el número (`antes_prediccion_semana_letra_200.png`). |
| IA-2: Predicción crea su propia API y no recibe la de Mi catálogo | **Confirmado** | Media | Con «Error de conexión» elegido en Mi catálogo (`antes_mi_catalogo_modo_error.png`), Predicción muestra datos normales (`antes_prediccion_modo_error.png`). |
| IA-3: los números de la gráfica de Predicción se parten con la letra al 200 % | **Falso positivo** | — | Las seis columnas miden unos 46 px y un número de dos cifras en Roboto a 24 px ocupa menos. En la captura todos los números se leen en una línea (`prediccion_grafica_letra_200.png`). La prueba «los números de la gráfica no se parten» pasa. La prueba falla solo con la letra de cuadros que Flutter usa por defecto en las pruebas, que es más ancha que la real: por eso la prueba carga Roboto. |
| IA-11: hay una contraseña escrita en `formulario_ingreso.dart:26` y `formulario_registro.dart:28` | **Falso positivo** | — | `_contrasena` es el nombre del `TextEditingController` del campo, no un valor. Ninguna línea de mis archivos tiene una clave escrita y el grep del eje 7 sale vacío en mis archivos. |
| IA-4: la vista arma la lista de productos y lee la sesión global | **Confirmado** | Media | `demanda_screen.dart:31-37`. Queda en el plan (view model). |
| IA-5: Editar perfil llama a `ServicioCuentas.instancia` | **Confirmado** | Media | `editar_perfil_screen.dart:46`. Queda en el plan del grupo (Provider). |
| IA-6: navegación con `Navigator` y sin `go_router` | **Confirmado** | Media | 15 líneas en mis archivos. Plan del grupo, issue #5 de Deyvi. |
| IA-7: no hay prueba de un view model | **Confirmado** | Media | No existe ningún `ViewModel` en `lib/`. Queda en el plan. |
| IA-8: 54 `fontSize:` escritos a mano | **Preferencia** | Baja | No rompe nada visible: con la letra al 200 % los textos crecen igual. Plan para la semana 9. |
| IA-9: 4 `Color(0x…)` en `cabecera_acceso.dart` | **Preferencia** | Baja | Son colores de la ilustración del paisaje, no de textos, y el ingreso se muestra siempre claro. |
| IA-10: archivos de más de 250 líneas | **Preferencia** | Baja | `welcome_screen.dart` y `cabecera_acceso.dart` son sobre todo animación y dibujo, sin datos ni lógica de negocio. `publicar_producto_screen.dart` (767 líneas) sí mezcla formulario y validación, y queda en el plan. |

## Resumen

- **Confirmados:** 7 (IA-1, V-1, IA-2, IA-4, IA-5, IA-6 e IA-7).
- **Falsos positivos:** 2 (IA-3 e IA-11).
- **Exageración:** 1 (IA-1, que no falla en los teléfonos de 412 px).
- **Preferencias:** 3 (IA-8, IA-9 e IA-10).
- **Corregidos en esta rama:** IA-1, V-1 e IA-2.

## Cómo comprobé las correcciones

| Corrección | Prueba (en `auditoria_felix_test.dart`) | Captura después |
|---|---|---|
| IA-1: botón que crece con la letra | «con letra al 200 % el botón de publicar se lee entero» | `despues_publicar_letra_200_360px.png` |
| V-1: tarjeta de la semana | «con letra al 200 % la tarjeta de la semana no se desborda» | `despues_prediccion_semana_letra_200.png` |
| IA-2: misma API en Predicción | «Mi catálogo le pasa su API a Predicción» y «el modo de prueba elegido en Mi catálogo llega a Predicción» | `despues_prediccion_modo_error.png` |

`flutter test`: 125 pruebas aprobadas antes y 130 después (las 5 nuevas). `flutter analyze`: 0 errores y 0 advertencias antes y después. Los 90 y 92 avisos son el mismo «info» por el import de `material.dart`; los 2 nuevos vienen de los 2 archivos de prueba agregados.
