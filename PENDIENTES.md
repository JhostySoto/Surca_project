# Surca: en qué vamos y qué falta

Actualizado: 07/12/2026. Rama de trabajo: `jhosty-soto`. Este archivo no tiene claves ni contraseñas.

## Dónde está cada cosa

| Carpeta | Contenido |
|---|---|
| `Frontend_Surca` | App en Flutter |
| `Backend_Surca` | API en Node.js, TypeScript y Express |
| `AI_Surca` | Modelo de estimación de demanda (con datos simulados) |

Use siempre las carpetas de `Surca_project`. En `Flutter_Surca` hay copias viejas.

## Decisiones vigentes

- Base de datos: **Supabase** (PostgreSQL), plan gratuito, región São Paulo.
- Cuentas e inicio de sesión: **Firebase Authentication**, que también recupera la contraseña.
- La app habla con la API, y solo la API habla con la base.
- Las claves van en los archivos `.env` del backend y de la IA, nunca en la app ni en Git.
- Los cambios de la base se hacen con archivos numerados en `Backend_Surca/db/` y se aplican con `pnpm db:migrar`, no a mano en Supabase.

## Hecho

**App**
- Encabezado nuevo del productor, con sol y luna según el modo claro u oscuro.
- Filtro de alimentos con 11 categorías (legumbres, hierbas, huevos, carnes, café y cacao, miel y panela son nuevas).
- Paisaje con sol y luna en las cuatro secciones del comprador, igual que en el productor.
- Sin la API, el panel del administrador muestra datos simulados (con su aviso), también en el teléfono.
- Panel del administrador con sección Perfil (ahí se cierra sesión); sin botones arriba, se actualiza al deslizar.
- Mis pedidos muestra el avance (enviado, confirmado, entregado o rechazado) y se actualiza al deslizar.
- El carrito se agrupa por productor (subtotal de cada uno) y Mis pedidos muestra a quién se compró.
- El carrito envía todos los productos a la vez. La categoría "Otros" ya no se ofrece.
- Animación de carga, foto ampliable y edición de nombre, precio y disponibilidad.
- Inicio de sesión con Google en Android (en Chrome es una cuenta simulada) y también con correo y contraseña.
- Panel del administrador (Resumen, Usuarios, Productos, Pedidos y Registro), para teléfono y pantalla ancha. En Chrome se ve con datos simulados; en el teléfono no inventa datos y necesita la API.
- Última revisión (07/12/2026): 158 pruebas pasan y `flutter analyze` sin avisos.

**Base de datos**
- Esquema cargado en Supabase, con seguridad por filas (RLS).
- Cuentas limitadas para la API y para la IA, con la conexión probada.

**API**
- Verifica el inicio de sesión de Firebase y exige el correo verificado.
- Usuarios: crear y consultar el perfil.
- Productos: ver catálogo, publicar sin duplicar, editar, desactivar y cambiar disponibilidad.
- Pedidos: hacer un pedido (una sola vez aunque se envíe dos), ver los propios, ver los recibidos y confirmar, rechazar o entregar.
- Límite de peticiones.
- Datos del local, contacto y segunda presentación.
- Comando `pnpm db:migrar` para aplicar los cambios de la base sin pegar SQL.
- Administrador: consultar, desactivar cuentas y ocultar productos con motivo y registro. El rol solo se asigna con `pnpm db:admin`.
- Las 65 pruebas pasan, incluidas las de base de datos (PostgreSQL temporal).

**Importante:** la app usa la API solo si se arranca con `--dart-define=SURCA_API=...`; si no, sigue hablando directo con Firebase. Falta probarlo en un teléfono.

## Pendientes, en orden

1. [x] **Pruebas con base de datos:** 43 de 43 pasan con el PostgreSQL local, sin Docker. Se indica la dirección en `SURCA_TEST_DB_URL`.
2. [x] **Rutas de pedidos** en la API, probadas.
3. [ ] **Completar la base** con lo que la app usa:
   - [x] datos del local, teléfono y sector, y segunda presentación (código y pruebas);
   - [x] cambio 002 aplicado en Supabase y verificado (07/12/2026);
   - [ ] fotos (Supabase Storage).
4. [ ] **Conectar la app a la API:** el código está listo y probado contra la API en la computadora; falta probarlo en el teléfono (pasos en `Frontend_Surca/README.md`). Sin `SURCA_API` la app sigue usando Firestore.
5. [ ] **Caché del catálogo con SQLite** (está en el alcance y todavía no existe):
   - guardar el último catálogo descargado;
   - guardar el rol, para saber qué pantalla abrir sin red;
   - al abrir sin conexión, entrar con la sesión guardada y mostrar la copia con un aviso de que puede estar desactualizada;
   - sin conexión no se hacen pedidos ni publicaciones;
   - decidir qué se muestra si las fotos no están guardadas.
6. [ ] **Ruta de demanda** (`GET /demanda`) y que el modelo escriba las estimaciones en la base.
7. [ ] **Administrador con datos reales:**
   - [x] cambios 003 y 004 aplicados en Supabase (07/12/2026); la base local sigue sin ellos;
   - [ ] crear la cuenta del administrador y darle el rol (`pnpm db:admin supabase correo`);
   - [ ] aplicarlos en Supabase cuando se decida (**sin él, las rutas de productos y pedidos fallan contra Supabase**);
   - [ ] avisar al productor en su app cuando un producto quede oculto;
   - [ ] acordarlo con el equipo y el docente y añadirlo a requisitos e historias de usuario.
8. [ ] **Probar en un Android físico**, incluido el ingreso con Google y abrir la app sin internet.
9. [ ] **Guardar los cambios en Git.** Hay trabajo sin commit en las tres carpetas.

## Por decidir sobre el ingreso

Google es la forma más rápida y entrega el correo ya verificado. La primera vez necesita internet; después la sesión queda guardada.

- [ ] ¿Se mantienen las dos formas (Google y correo con contraseña) o solo Google? Sugerencia: las dos, con Google como principal.

## Antes de publicar la API

- [ ] Verificar el certificado de la conexión a Supabase (hoy va cifrada, pero sin validarlo).
- [ ] Permitir solo los orígenes necesarios (CORS).
- [ ] Quitar `JWT_SECRET` y `bcryptjs`, que ya no se usan con Firebase.
- [ ] Respaldos propios y una tarea diaria para que Supabase no pause el proyecto (se pausa tras unos 7 días con poca actividad; los datos no se pierden).

## Documentación y asuntos del equipo

- [ ] Cambiar el ADR-002, que todavía dice MySQL.
- [ ] Decidir en la tarea GA-2.1 si van 3 o 7 requisitos funcionales y 5 no funcionales, y revisar las referencias 1.4.
- [ ] Borrar en Supabase las consultas SQL guardadas en "Private" (tuvieron contraseñas que ya se cambiaron).
- [ ] Definir roles del equipo, contacto del cliente y cómo entra Estructura de Datos.
- [ ] Logo y paleta definitivos.
- [ ] Confirmar la publicación en pruebas internas de Google Play con la cuenta del profesor.

## Ideas para después

- Versión web: no está en el alcance actual. El panel del administrador ya usa la pantalla ancha. Falta configurar Firebase para web, adaptar las demás pantallas y publicar la API.

## Cómo correrlo

App en el navegador (desde `Frontend_Surca`):

```powershell
flutter run -d chrome
```

API (desde `Backend_Surca`, con el `.env` ya creado; responde en `http://localhost:3000/api/salud`):

```powershell
pnpm dev
```

Pruebas de la API:

```powershell
pnpm test
```
