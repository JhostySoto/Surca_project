-- Cambio 012: el script de demanda necesita saber el nombre del producto y si está
-- publicado. Solo da permiso de lectura de esas columnas; no cambia datos.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'surca_ia') THEN
    GRANT SELECT (nombre, activo, presentacion_de) ON productos TO surca_ia;
  END IF;
END $$;
