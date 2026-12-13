-- Cambio 005: la sesión vence tras una hora sin uso y se anula al cerrarla.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

-- Las escribe solo la API, que ya tiene permiso sobre toda la tabla usuarios.
ALTER TABLE usuarios ADD COLUMN ultima_actividad  timestamptz(3) NULL;
ALTER TABLE usuarios ADD COLUMN sesion_cerrada_en timestamptz(3) NULL;
