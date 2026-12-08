-- Cambio 003: cuenta de administrador, publicaciones bloqueadas y registro de acciones.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

-- El rol se asigna solo con: pnpm db:admin ...  (nunca desde la app).
ALTER TYPE rol_usuario ADD VALUE IF NOT EXISTS 'admin';

-- Aparte de "activo" (que maneja el productor), para que no pueda volver a mostrar lo bloqueado.
ALTER TABLE productos ADD COLUMN bloqueado boolean NOT NULL DEFAULT FALSE;

CREATE TABLE acciones_admin (
  id          uuid           NOT NULL DEFAULT gen_random_uuid(),
  admin_id    uuid           NOT NULL,
  accion      varchar(30)    NOT NULL,
  objetivo_id uuid           NOT NULL, -- la cuenta o el producto afectado
  motivo      varchar(200)   NOT NULL DEFAULT '',
  creado_en   timestamptz(3) NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  CONSTRAINT ck_acciones_tipo CHECK (accion IN
    ('desactivar_cuenta', 'activar_cuenta', 'ocultar_producto', 'mostrar_producto')),
  CONSTRAINT fk_acciones_admin FOREIGN KEY (admin_id) REFERENCES usuarios (id)
);

ALTER TABLE acciones_admin ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON acciones_admin FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON acciones_admin FROM authenticated;
  END IF;
  -- La API puede anotar y leer, pero no cambiar ni borrar el registro.
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'surca_api') THEN
    GRANT SELECT, INSERT ON acciones_admin TO surca_api;
    CREATE POLICY api_acciones_leer ON acciones_admin FOR SELECT TO surca_api USING (true);
    CREATE POLICY api_acciones_anotar ON acciones_admin FOR INSERT TO surca_api WITH CHECK (true);
  END IF;
END $$;
