-- Cambio 008: si el repartidor está disponible para recibir pedidos. Solo agrega.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

ALTER TABLE repartidores ADD COLUMN disponible boolean NOT NULL DEFAULT TRUE;
