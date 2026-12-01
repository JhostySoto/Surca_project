# Surca

App móvil que conecta a productores locales de Loja con compradores, sin intermediarios. Proyecto integrador de la UIDE Loja (octubre 2026 a febrero 2027).

## Carpetas

| Carpeta | Contenido | Cómo empezar |
|---|---|---|
| [Frontend_Surca](Frontend_Surca) | App en Flutter | [README](Frontend_Surca/README.md) |
| [Backend_Surca](Backend_Surca) | API en Node.js, TypeScript y Express con MySQL | [README](Backend_Surca/README.md) |
| [AI_Surca](AI_Surca) | Estimación de demanda con Python y scikit-learn | [README](AI_Surca/README.md) |

Los comandos de cada README se ejecutan dentro de su carpeta.

Todos los datos de ejemplo son **simulados**.

## GPE S6: tema y diseño adaptable

El tema del grupo está en `Frontend_Surca/lib/tema/tema_app.dart`.

| Integrante | Pantallas | Estado |
|---|---|---|
| Jhosty Soto | Catálogo y categorías | Listo en código, faltan capturas |
| Deyvi Masache | Detalle, carrito, pedido enviado y pedidos | Pendiente |
| Félix Rodas | Pantallas del productor, perfil, ingreso y bienvenida | Pendiente |

### Contraste

Calculado con la fórmula de WCAG. El mínimo para texto normal es 4.5.

| Pantalla y texto | Claro | Oscuro |
|---|---|---|
| Catálogo, título | 6.01 | 9.50 |
| Catálogo, nombre del producto | 9.73 | 8.84 |
| Catálogo, precio | 6.82 | 8.42 |
| Catálogo, categoría de la tarjeta | 7.40 | 5.71 |
| Barra de abajo, sección sin elegir | 5.33 | 5.33 |
