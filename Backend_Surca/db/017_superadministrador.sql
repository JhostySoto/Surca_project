-- Cambio 017: rol de superadministrador, que cambia el rol de otras cuentas. No borra nada.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase

-- El rol se asigna solo con: pnpm db:admin ... --super  (nunca desde la app).
ALTER TYPE rol_usuario ADD VALUE IF NOT EXISTS 'superadmin';

ALTER TABLE acciones_admin DROP CONSTRAINT ck_acciones_tipo;
ALTER TABLE acciones_admin ADD CONSTRAINT ck_acciones_tipo CHECK (accion IN
  ('desactivar_cuenta', 'activar_cuenta', 'ocultar_producto', 'mostrar_producto',
   'aprobar_producto', 'rechazar_producto', 'aprobar_repartidor', 'rechazar_repartidor', 'cambiar_rol'));
