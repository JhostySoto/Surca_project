# Surca

App móvil que conecta a productores locales de Loja con compradores, sin intermediarios. Proyecto integrador de la UIDE Loja (octubre 2026 a febrero 2027).

**Repositorio:** https://github.com/JhostySoto/Surca_project

## Carpetas

| Carpeta | Contenido | Cómo empezar |
|---|---|---|
| [Frontend_Surca](Frontend_Surca) | App en Flutter | [README](Frontend_Surca/README.md) |
| [Backend_Surca](Backend_Surca) | API en Node.js, TypeScript y Express con PostgreSQL | [README](Backend_Surca/README.md) |
| [AI_Surca](AI_Surca) | Estimación de demanda con Python y scikit-learn | [README](AI_Surca/README.md) |

Los comandos de cada README se ejecutan dentro de su carpeta.

Todos los datos de ejemplo son **simulados**.

## GPE S6: tema y diseño adaptable

El tema del grupo está en `Frontend_Surca/lib/tema/tema_app.dart`.

| Integrante | Pantallas | Estado |
|---|---|---|
| Jhosty Soto | Catálogo y categorías | Listo en código, faltan capturas |
| Deyvi Masache | Detalle, carrito, pedido enviado y pedidos | Listo en código, faltan capturas |
| Félix Rodas | Pantallas del productor, perfil, ingreso y bienvenida | Listo en código, faltan capturas |

### Contraste

Calculado con la fórmula de WCAG. El mínimo para texto normal es 4.5.

| Pantalla y texto | Claro | Oscuro |
|---|---|---|
| Catálogo, título | 6.01 | 9.50 |
| Catálogo, nombre del producto | 9.73 | 8.84 |
| Catálogo, precio | 6.82 | 8.42 |
| Catálogo, categoría de la tarjeta | 7.40 | 5.71 |
| Barra de abajo, sección sin elegir | 5.33 | 5.33 |
| Detalle, precio y datos | 6.01 | 9.50 |
| Detalle, «Pedir por» y total | 8.57 | 9.98 |
| Detalle, opción elegida | 8.57 | 9.98 |
| Carrito, nombre del producto | 9.73 | 8.84 |
| Carrito, precio por unidad | 6.82 | 8.42 |
| Pedido enviado, total | 9.73 | 8.84 |
| Pedidos, cantidad y fecha | 6.82 | 8.42 |
| Confirmar pedido, título | 15.21 | 15.02 |
| Mi catálogo, nombre del producto | 9.73 | 8.84 |
| Mi catálogo, precio y disponibles | 6.82 | 8.42 |
| Tarjeta de predicción, texto crema sobre verde | 8.57 | 8.57 |
| Predicción, cantidad estimada | 9.73 | 8.84 |
| Predicción, textos secundarios | 6.82 | 8.42 |
| Publicar producto, título del paso | 6.01 | 9.50 |
| Perfil y configuración, opciones del menú | 17.26 | 13.31 |
| Ingreso, frase debajo del título (siempre claro) | 6.01 | 6.01 |
| Bienvenida, nombre y frase sobre el paisaje (siempre claro) | 8.57 | 8.57 |

### Capturas

Cuatro capturas por pantalla trabajada: claro, oscuro, horizontal y letra al máximo. Las imágenes están en `docs/capturas/`.

| Pantalla | Claro | Oscuro | Horizontal | Letra al máximo |
|---|---|---|---|---|
| Catálogo (Jhosty) | Pendiente | Pendiente | <img src="docs/capturas/catalogo_horizontal.png" width="180"> | Pendiente |
| Pedidos (Deyvi) | Pendiente | <img src="docs/capturas/pedidos_oscuro.png" width="180"> | Pendiente | Pendiente |
| Mi Perfil (Félix) | <img src="docs/capturas/perfil_claro.png" width="180"> | <img src="docs/capturas/perfil_oscuro.png" width="180"> | Pendiente | Pendiente |
