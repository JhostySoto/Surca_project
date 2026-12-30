# Backend_Surca

API REST de Surca: conecta a productores locales de Loja con compradores.

**Tecnologías:** Node.js · TypeScript · Express 5 · PostgreSQL · Firebase Authentication · pnpm

## Cómo correrlo

Necesitas Node 20 o más, pnpm y Docker.

```bash
pnpm install
cp .env.example .env        # y cambia JWT_SECRET
docker compose up -d        # PostgreSQL con el esquema de db/schema.sql
pnpm dev                    # http://localhost:3000/api/salud
```

## Comandos

| Comando | Qué hace |
|---|---|
| `pnpm dev` | Arranca la API y se reinicia al guardar |
| `pnpm test` | Corre las pruebas (Vitest + Supertest) |
| `pnpm typecheck` | Revisa los tipos de TypeScript |
| `pnpm build` y `pnpm start` | Compila y arranca la versión final |

## Cambios de la base

Los cambios van como archivos numerados en `db/` (`002_...`, `003_...`) y no se editan una vez aplicados. Un solo comando aplica los que falten:

```bash
pnpm db:migrar local      # base `surca` de esta computadora
pnpm db:migrar supabase   # la de la nube
```

Pide la contraseña de administración cada vez (no la guarda), muestra qué va a aplicar y espera que escribas `si`. Cada archivo entra completo o no entra.

## Administrador

Nadie puede registrarse como administrador. La persona crea una cuenta normal (que no tenga productos ni pedidos) y desde esta computadora se le asigna el rol, después de aplicar los cambios de la base:

```powershell
pnpm db:admin local correo@ejemplo.com
```

Con `supabase` en vez de `local` se hace en la nube. Las rutas `/api/admin/...` consultan usuarios, productos y pedidos, desactivan cuentas y ocultan productos; cada cambio queda en `acciones_admin`. No entregan teléfono ni sector.

## Revisión de fotos

Las fotos de productos pasan por un modelo gratuito que corre en este servidor. Reconoce contenido sexual y gore; no reconoce peleas ni armas. Si sospecha, el producto se oculta hasta que el administrador decida.

El modelo no está en el repositorio. Descárgalo una vez en la carpeta `modelos/`:

```
curl -L --create-dirs -o modelos/image-safety-classifier-s.onnx https://huggingface.co/OwenElliott/image-safety-classifier-s/resolve/main/onnx/image-safety-classifier-s.onnx
```

Se enciende al arrancar si está el modelo y la base ya tiene el cambio `009`.

## Estructura

```
src/
  app.ts          configura Express (sin abrir puerto, para poder probarla)
  server.ts       arranca el servidor
  config/env.ts   variables de entorno validadas con zod
  auth/           verificación del token de Firebase
  middleware/     sesión, límites de peticiones y errores
  db/pool.ts      conexión a PostgreSQL
  routes/         una carpeta o archivo por recurso
  services/       reglas del negocio (pedidos e inventario)
db/schema.sql     tablas: usuarios, productos, pedidos, estimaciones
db/NNN_*.sql      cambios posteriores, en orden (`pnpm db:migrar`)
db/permisos.sql   cuentas de PostgreSQL con permisos limitados y sus políticas
tests/            pruebas
docs/openapi.yaml contrato de la API
```

## Estado

Funcionan `/api/salud` y las rutas de usuarios, productores, productos, pedidos y administración. El inicio de sesión se hace en la app con Firebase y la API verifica ese token (`FIREBASE_PROJECT_ID` en `.env`). Faltan la demanda y la subida de fotos. El contrato está en `docs/openapi.yaml`.

Las pruebas de la base se saltan si no se indica un PostgreSQL de prueba. Usa uno desechable, porque las pruebas crean y borran sus propias bases y cuentas temporales:

```bash
SURCA_TEST_DB_URL=postgres://postgres:surca_root_dev@127.0.0.1:5433/postgres pnpm test
```

Si ya tenías el contenedor creado con el esquema anterior, hay que reiniciarlo. Para reiniciar la base de datos desde cero: `docker compose down -v && docker compose up -d`.

## Calificaciones de productores

Un comprador pone de 1 a 5 estrellas a un productor desde un pedido propio ya entregado (una opinión por productor; puede cambiarla). Necesita el cambio `010`: `pnpm db:migrar supabase`. Sin él, la app no muestra estrellas.

## Correos de la cuenta con el diseño de Surca

Sin configurar nada, los correos de verificación y de contraseña los sigue enviando Firebase. Para que salgan de la API:

1. Cree un correo para Surca (por ejemplo en Gmail), active la verificación en dos pasos y genere una **contraseña de aplicación**.
2. En la consola de Firebase: Configuración del proyecto, Cuentas de servicio, **Generar nueva clave privada**. Guarde el archivo fuera del proyecto. Da control total del proyecto de Firebase: no lo comparta ni lo suba a Git.
3. Complete en `.env`: `SMTP_HOST`, `SMTP_PUERTO`, `SMTP_USUARIO`, `SMTP_CLAVE` y `FIREBASE_CREDENCIALES` (ruta del archivo).
4. Reinicie la API. Debe decir `Correos de Surca encendidos`.

`pnpm correos:muestra` deja en `muestras/` cómo se ven, sin enviar nada. La app usa estos correos solo cuando se compila con `SURCA_API` y la API está encendida.

## Traducción al inglés de lo que escribe el productor

1. `pnpm db:migrar supabase` (aplica `011_traducciones.sql`, que agrega columnas en inglés).
2. `pnpm modelo:traductor` (baja el modelo libre `opus-mt-es-en`, unos 120 MB, a `modelos/`).
3. Reinicie la API. Debe decir `Traducción al inglés encendida`.

Se traducen el nombre y la descripción del producto y la historia del local; no los nombres de fincas, personas ni lugares. Al guardar se traduce aparte; mientras tanto se ve en español. La traducción es automática y puede tener errores.

## Estimación de demanda

`GET /api/demanda?producto=&semanas=2` (solo productores, solo sus productos). `producto` es opcional y `semanas` es 1 o 2. La API solo lee la tabla `estimaciones`; la llena el script `surca_ai.estimar` de `AI_Surca`, que necesita el cambio `012_ia_nombres.sql`.
