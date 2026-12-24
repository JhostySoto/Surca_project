-- Cambio 010: estrellas que un comprador le pone a un productor. Solo agrega.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

CREATE TABLE calificaciones (
  comprador_id   uuid           NOT NULL REFERENCES usuarios (id),
  productor_id   uuid           NOT NULL REFERENCES usuarios (id),
  -- El pedido entregado que le da derecho a opinar.
  pedido_id      uuid           NOT NULL REFERENCES pedidos (id) ON DELETE CASCADE,
  estrellas      smallint       NOT NULL,
  creado_en      timestamptz(3) NOT NULL DEFAULT now(),
  actualizado_en timestamptz(3) NOT NULL DEFAULT now(),
  -- Una opinión por persona y productor: volver a calificar la cambia.
  PRIMARY KEY (comprador_id, productor_id),
  CONSTRAINT ck_calificaciones_estrellas CHECK (estrellas BETWEEN 1 AND 5)
);
CREATE INDEX idx_calificaciones_productor ON calificaciones (productor_id);
CREATE TRIGGER tr_calificaciones_actualizado BEFORE UPDATE ON calificaciones
  FOR EACH ROW EXECUTE FUNCTION poner_actualizado_en();

ALTER TABLE calificaciones ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON calificaciones FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON calificaciones FROM authenticated;
  END IF;
  -- En una base local sin la cuenta limitada este bloque no hace nada.
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'surca_api') THEN
    GRANT SELECT, INSERT, UPDATE ON calificaciones TO surca_api;
    CREATE POLICY api_calificaciones ON calificaciones FOR ALL TO surca_api USING (true) WITH CHECK (true);
  END IF;
END $$;
