-- Cambio 015: entregas a domicilio y calificación del repartidor. Solo agrega; no borra nada.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

-- Dónde entregar y quién lo lleva. Los pedidos sin dirección no los ve ningún repartidor.
-- La dirección y el celular son datos personales (LOPDP).
ALTER TABLE pedidos
  ADD COLUMN entrega_direccion varchar(200)   NOT NULL DEFAULT '',
  ADD COLUMN entrega_canton    varchar(60)    NOT NULL DEFAULT '',
  ADD COLUMN entrega_telefono  varchar(10)    NOT NULL DEFAULT '',
  ADD COLUMN entrega_pago      varchar(13)    NOT NULL DEFAULT 'al_recibir',
  ADD COLUMN repartidor_id     uuid           NULL REFERENCES usuarios (id),
  ADD COLUMN tomado_en         timestamptz(3) NULL,
  ADD COLUMN entregado_en      timestamptz(3) NULL,
  ADD CONSTRAINT ck_pedidos_entrega_pago CHECK (entrega_pago IN ('al_recibir', 'transferencia'));

CREATE INDEX idx_pedidos_repartidor ON pedidos (repartidor_id, estado);
CREATE INDEX idx_pedidos_por_repartir ON pedidos (entrega_canton)
  WHERE estado = 'confirmado' AND repartidor_id IS NULL;

CREATE TABLE calificaciones_repartidor (
  comprador_id   uuid           NOT NULL REFERENCES usuarios (id),
  repartidor_id  uuid           NOT NULL REFERENCES usuarios (id),
  -- El pedido entregado que le da derecho a opinar.
  pedido_id      uuid           NOT NULL REFERENCES pedidos (id) ON DELETE CASCADE,
  estrellas      smallint       NOT NULL,
  creado_en      timestamptz(3) NOT NULL DEFAULT now(),
  actualizado_en timestamptz(3) NOT NULL DEFAULT now(),
  -- Una opinión por persona y repartidor: volver a calificar la cambia.
  PRIMARY KEY (comprador_id, repartidor_id),
  CONSTRAINT ck_calificaciones_repartidor CHECK (estrellas BETWEEN 1 AND 5)
);
CREATE INDEX idx_calificaciones_repartidor ON calificaciones_repartidor (repartidor_id);
CREATE TRIGGER tr_calificaciones_repartidor_actualizado BEFORE UPDATE ON calificaciones_repartidor
  FOR EACH ROW EXECUTE FUNCTION poner_actualizado_en();

ALTER TABLE calificaciones_repartidor ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON calificaciones_repartidor FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON calificaciones_repartidor FROM authenticated;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'surca_api') THEN
    GRANT SELECT, INSERT, UPDATE ON calificaciones_repartidor TO surca_api;
    CREATE POLICY api_calificaciones_repartidor ON calificaciones_repartidor
      FOR ALL TO surca_api USING (true) WITH CHECK (true);
  END IF;
END $$;
