-- Cambio 014: revisión del repartidor por el administrador. Solo agrega; no borra nada.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

-- Las cuentas que ya existen quedan pendientes hasta que el administrador las apruebe.
ALTER TABLE repartidores
  ADD COLUMN revision        varchar(10)    NOT NULL DEFAULT 'pendiente',
  ADD COLUMN revision_motivo varchar(200)   NOT NULL DEFAULT '',
  ADD COLUMN revisado_en     timestamptz(3) NULL,
  ADD CONSTRAINT ck_repartidores_revision CHECK (revision IN ('pendiente', 'aprobado', 'rechazado'));

-- Fotos de evidencia. Van aparte de "fotos" para que ninguna ruta pública pueda entregarlas.
-- Son datos personales (LOPDP): solo las pide el administrador.
CREATE TABLE documentos_repartidor (
  usuario_id     uuid           NOT NULL REFERENCES usuarios (id) ON DELETE CASCADE,
  documento      varchar(10)    NOT NULL,
  datos          bytea          NOT NULL,
  tipo           varchar(20)    NOT NULL,
  actualizado_en timestamptz(3) NOT NULL DEFAULT now(),
  PRIMARY KEY (usuario_id, documento),
  CONSTRAINT ck_documentos_nombre CHECK (documento IN ('vehiculo', 'licencia')),
  CONSTRAINT ck_documentos_tipo CHECK (tipo IN ('image/jpeg', 'image/png', 'image/webp')),
  CONSTRAINT ck_documentos_peso CHECK (octet_length(datos) <= 2097152)
);

ALTER TABLE acciones_admin DROP CONSTRAINT ck_acciones_tipo;
ALTER TABLE acciones_admin ADD CONSTRAINT ck_acciones_tipo CHECK (accion IN
  ('desactivar_cuenta', 'activar_cuenta', 'ocultar_producto', 'mostrar_producto',
   'aprobar_producto', 'rechazar_producto', 'aprobar_repartidor', 'rechazar_repartidor'));

ALTER TABLE documentos_repartidor ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON documentos_repartidor FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON documentos_repartidor FROM authenticated;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'surca_api') THEN
    GRANT SELECT, INSERT, UPDATE, DELETE ON documentos_repartidor TO surca_api;
    CREATE POLICY api_documentos ON documentos_repartidor FOR ALL TO surca_api USING (true) WITH CHECK (true);
  END IF;
END $$;
