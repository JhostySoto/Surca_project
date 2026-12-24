-- Cambio 006: cuenta de repartidor y sus datos. Solo agrega; no borra nada.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

ALTER TYPE rol_usuario ADD VALUE IF NOT EXISTS 'repartidor';

-- Nombre, celular y sector ya están en usuarios. Aquí va lo propio del reparto.
-- La cédula no se guarda: la app no la necesita (LOPDP, solo lo necesario).
CREATE TABLE repartidores (
  usuario_id     uuid           NOT NULL,
  vehiculo       varchar(20)    NOT NULL DEFAULT '',
  cilindraje     varchar(8)     NOT NULL DEFAULT '',
  placa          varchar(10)    NOT NULL DEFAULT '',
  licencia       boolean        NOT NULL DEFAULT FALSE, -- declarada por la persona, nadie la verifica
  turnos         text[]         NOT NULL DEFAULT '{}',
  creado_en      timestamptz(3) NOT NULL DEFAULT now(),
  actualizado_en timestamptz(3) NOT NULL DEFAULT now(),
  PRIMARY KEY (usuario_id),
  CONSTRAINT ck_repartidores_turnos CHECK (turnos <@ ARRAY['manana', 'tarde', 'noche']),
  CONSTRAINT fk_repartidores_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
);

CREATE TRIGGER tr_repartidores_actualizado BEFORE UPDATE ON repartidores
  FOR EACH ROW EXECUTE FUNCTION poner_actualizado_en();

ALTER TABLE repartidores ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON repartidores FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON repartidores FROM authenticated;
  END IF;
  -- En una base local sin la cuenta limitada este bloque no hace nada.
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'surca_api') THEN
    GRANT SELECT, INSERT, UPDATE ON repartidores TO surca_api;
    CREATE POLICY api_repartidores ON repartidores FOR ALL TO surca_api USING (true) WITH CHECK (true);
  END IF;
END $$;
