-- Cambio 002: datos del local, datos de contacto y segunda presentación de un producto.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

ALTER TABLE usuarios
  ADD COLUMN telefono varchar(16) NOT NULL DEFAULT '',
  ADD COLUMN sector   varchar(60) NOT NULL DEFAULT '';

-- Lo que ven los compradores sobre el local de un productor.
CREATE TABLE locales (
  usuario_id     uuid           NOT NULL,
  nombre_local   varchar(28)    NOT NULL,
  tipo           varchar(10)    NOT NULL,
  origen         varchar(30)    NOT NULL, -- sector o parroquia
  historia       varchar(240)   NOT NULL DEFAULT '',
  telefono       varchar(16)    NOT NULL DEFAULT '', -- opcional y visible para los compradores
  creado_en      timestamptz(3) NOT NULL DEFAULT now(),
  actualizado_en timestamptz(3) NOT NULL DEFAULT now(),
  PRIMARY KEY (usuario_id),
  CONSTRAINT ck_locales_tipo CHECK (tipo IN ('Finca', 'Hacienda', 'Granja', 'Huerto', 'Otro')),
  CONSTRAINT fk_locales_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
);
CREATE UNIQUE INDEX uq_locales_nombre ON locales (lower(nombre_local));
CREATE TRIGGER tr_locales_actualizado BEFORE UPDATE ON locales
  FOR EACH ROW EXECUTE FUNCTION poner_actualizado_en();

-- La otra forma de vender un producto (por ejemplo, por unidad además de por libra) es una
-- fila propia, con su precio y su inventario, que apunta al producto principal.
ALTER TABLE productos ADD COLUMN presentacion_de uuid NULL REFERENCES productos (id);
CREATE UNIQUE INDEX uq_productos_presentacion ON productos (presentacion_de)
  WHERE presentacion_de IS NOT NULL;

ALTER TABLE locales ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON locales FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON locales FROM authenticated;
  END IF;
  -- En una base local sin la cuenta limitada este bloque no hace nada.
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'surca_api') THEN
    GRANT SELECT, INSERT, UPDATE, DELETE ON locales TO surca_api;
    CREATE POLICY api_locales ON locales FOR ALL TO surca_api USING (true) WITH CHECK (true);
  END IF;
END $$;
