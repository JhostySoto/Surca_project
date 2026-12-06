# Backend_Surca

API REST de Surca: conecta a productores locales de Loja con compradores.

**Tecnologías:** Node.js · TypeScript · Express 5 · PostgreSQL · JWT · pnpm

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

## Estructura

```
src/
  app.ts          configura Express (sin abrir puerto, para poder probarla)
  server.ts       arranca el servidor
  config/env.ts   variables de entorno validadas con zod
  db/pool.ts      conexión a PostgreSQL
  routes/         una carpeta o archivo por recurso
  services/       reglas del negocio (pedidos e inventario)
db/schema.sql     tablas: usuarios, productos, pedidos, estimaciones
db/permisos.sql   cuentas de PostgreSQL con permisos limitados y sus políticas
tests/            pruebas
docs/openapi.yaml contrato de la API
```

## Estado

Ya funciona `GET /api/salud` y la lógica de pedidos e inventario (`src/services/pedidos.ts`), todavía sin rutas ni autenticación. El contrato de lo que falta está en `docs/openapi.yaml`.

Las pruebas de la base se saltan si no se indica un PostgreSQL de prueba. Usa uno desechable, porque las pruebas crean y borran sus propias bases y cuentas temporales:

```bash
SURCA_TEST_DB_URL=postgres://postgres:surca_root_dev@127.0.0.1:5433/postgres pnpm test
```

Si ya tenías el contenedor creado con el esquema anterior, hay que reiniciarlo. Para reiniciar la base de datos desde cero: `docker compose down -v && docker compose up -d`.
