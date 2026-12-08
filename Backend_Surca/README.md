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
