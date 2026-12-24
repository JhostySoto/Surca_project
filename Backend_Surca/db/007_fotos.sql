-- Cambio 007: fotos de productos y de perfil. Solo agrega; no borra nada.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

-- Las fotos van en la misma base: llegan ya reducidas desde la app.
CREATE TABLE fotos (
  id         uuid           NOT NULL DEFAULT gen_random_uuid(),
  datos      bytea          NOT NULL,
  tipo       varchar(20)    NOT NULL,
  creado_en  timestamptz(3) NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  CONSTRAINT ck_fotos_tipo CHECK (tipo IN ('image/jpeg', 'image/png', 'image/webp')),
  CONSTRAINT ck_fotos_peso CHECK (octet_length(datos) <= 2097152)
);

ALTER TABLE usuarios  ADD COLUMN foto_id uuid NULL REFERENCES fotos (id) ON DELETE SET NULL;
ALTER TABLE productos ADD COLUMN foto_id uuid NULL REFERENCES fotos (id) ON DELETE SET NULL;

ALTER TABLE fotos ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON fotos FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON fotos FROM authenticated;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'surca_api') THEN
    GRANT SELECT, INSERT, DELETE ON fotos TO surca_api;
    CREATE POLICY api_fotos ON fotos FOR ALL TO surca_api USING (true) WITH CHECK (true);
  END IF;
END $$;
