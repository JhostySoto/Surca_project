-- Cambio 016: el repartidor sube una segunda foto de su vehículo. No borra nada.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

ALTER TABLE documentos_repartidor DROP CONSTRAINT ck_documentos_nombre;
ALTER TABLE documentos_repartidor ADD CONSTRAINT ck_documentos_nombre
  CHECK (documento IN ('vehiculo', 'vehiculo2', 'licencia'));
