-- Cambio 009: fotos sospechosas que esperan la decisión del administrador. Solo agrega.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

CREATE TABLE alertas_contenido (
  id               uuid           NOT NULL DEFAULT gen_random_uuid(),
  producto_id      uuid           NOT NULL REFERENCES productos (id) ON DELETE CASCADE,
  foto_id          uuid           NULL REFERENCES fotos (id) ON DELETE SET NULL,
  motivo           varchar(20)    NOT NULL,
  puntaje          smallint       NOT NULL, -- de 0 a 100
  -- Si el administrador ya había ocultado el producto, aprobar la foto no lo vuelve a mostrar.
  estaba_bloqueado boolean        NOT NULL,
  estado           varchar(10)    NOT NULL DEFAULT 'pendiente',
  creado_en        timestamptz(3) NOT NULL DEFAULT now(),
  decidido_por     uuid           NULL REFERENCES usuarios (id),
  decidido_en      timestamptz(3) NULL,
  PRIMARY KEY (id),
  CONSTRAINT ck_alertas_motivo CHECK (motivo IN ('violencia', 'sexual', 'sin_revisar')),
  CONSTRAINT ck_alertas_puntaje CHECK (puntaje BETWEEN 0 AND 100),
  CONSTRAINT ck_alertas_estado CHECK (estado IN ('pendiente', 'aprobada', 'rechazada'))
);

-- Un producto tiene como máximo una foto esperando revisión.
CREATE UNIQUE INDEX alertas_pendiente ON alertas_contenido (producto_id) WHERE estado = 'pendiente';

ALTER TABLE acciones_admin DROP CONSTRAINT ck_acciones_tipo;
ALTER TABLE acciones_admin ADD CONSTRAINT ck_acciones_tipo CHECK (accion IN
  ('desactivar_cuenta', 'activar_cuenta', 'ocultar_producto', 'mostrar_producto',
   'aprobar_producto', 'rechazar_producto'));

ALTER TABLE alertas_contenido ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON alertas_contenido FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON alertas_contenido FROM authenticated;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'surca_api') THEN
    GRANT SELECT, INSERT, UPDATE, DELETE ON alertas_contenido TO surca_api;
    CREATE POLICY api_alertas ON alertas_contenido FOR ALL TO surca_api USING (true) WITH CHECK (true);
  END IF;
END $$;
