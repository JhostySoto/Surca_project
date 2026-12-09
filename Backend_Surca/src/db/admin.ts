import type { Client } from 'pg';

/**
 * Convierte en administrador una cuenta ya registrada. Solo si no tiene productos ni
 * pedidos, para que sea una cuenta aparte y no se mezcle con las compras o ventas.
 */
export async function darAdministrador(base: Client, correo: string) {
  const { rows } = await base.query(
    `SELECT id, nombre, rol,
            EXISTS (SELECT 1 FROM productos WHERE productor_id = u.id) AS vende,
            EXISTS (SELECT 1 FROM pedidos WHERE comprador_id = u.id) AS compra
       FROM usuarios u WHERE lower(correo) = lower($1)`,
    [correo.trim()],
  );
  const cuenta = rows[0];
  if (!cuenta) throw new Error('No hay una cuenta con ese correo. Primero regístrela en la app.');
  if (cuenta.rol === 'admin') return cuenta.nombre as string;
  if (cuenta.vende || cuenta.compra) {
    throw new Error('Esa cuenta ya tiene productos o pedidos. Use una cuenta aparte.');
  }
  await base.query("UPDATE usuarios SET rol = 'admin' WHERE id = $1", [cuenta.id]);
  return cuenta.nombre as string;
}
