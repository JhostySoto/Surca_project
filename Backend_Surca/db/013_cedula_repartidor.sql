-- Cambio 013: cédula del repartidor. Solo agrega una columna; no borra nada.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase
-- Es un dato personal (LOPDP): la API la guarda y no la devuelve.

ALTER TABLE repartidores ADD COLUMN cedula varchar(10) NOT NULL DEFAULT '';
