import { randomUUID } from 'node:crypto';
import type { Pool, PoolClient } from 'pg';

// Reglas de pedidos e inventario. La identidad (compradorId, productorId) la pone la ruta
// a partir del token verificado, nunca a partir de lo que envía la app.

export type EstadoPedido = 'enviado' | 'confirmado' | 'rechazado' | 'entregado';
export type NuevoEstado = Exclude<EstadoPedido, 'enviado'>;

export interface Pedido {
  id: string;
  producto_id: string;
  producto: string;
  productor: string;
  unidad: string;
  cantidad: number;
  precio_unitario_centavos: number;
  total_centavos: number;
  estado: EstadoPedido;
  creado_en: Date;
}

/** Error que la API le explica a la persona, con su código HTTP. */
export class ErrorPedido extends Error {
  constructor(
    readonly status: 400 | 404 | 409,
    mensaje: string,
    readonly detalle: { disponible?: number; precio_centavos?: number } = {},
  ) {
    super(mensaje);
    this.name = 'ErrorPedido';
  }
}

// Desde qué estado se puede pasar a cada uno y cuánto se mueve el inventario por unidad.
const CAMBIOS: Record<NuevoEstado, { desde: EstadoPedido; disponible: number; reservada: number }> = {
  confirmado: { desde: 'enviado', disponible: 0, reservada: 0 },
  rechazado: { desde: 'enviado', disponible: 1, reservada: -1 },
  entregado: { desde: 'confirmado', disponible: 0, reservada: -1 },
};

/** Nombre de quien vende (su local o, si no tiene, su nombre) para un pedido de `tabla`. */
export const columnaProductor = (tabla: 'pedidos' | 'p') =>
  `(SELECT COALESCE(vl.nombre_local, vu.nombre)
      FROM productos vp JOIN usuarios vu ON vu.id = vp.productor_id
      LEFT JOIN locales vl ON vl.usuario_id = vu.id
     WHERE vp.id = ${tabla}.producto_id) AS productor`;

const COLUMNAS = `id, producto_id, nombre_producto AS producto, unidad, cantidad,
  precio_unitario_centavos, total_centavos, estado, creado_en, ${columnaProductor('pedidos')}`;

const codigo = (error: unknown) => (error as { code?: string }).code;

// PostgreSQL rechaza un identificador que no sea un UUID, así que se revisa antes de consultar.
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Corre el trabajo en una transacción y la repite si PostgreSQL la cortó por un interbloqueo. */
async function enTransaccion<T>(pool: Pool, trabajo: (con: PoolClient) => Promise<T>): Promise<T> {
  for (let intento = 1; ; intento++) {
    const con = await pool.connect();
    try {
      // READ COMMITTED: después de esperar un bloqueo se ve lo que guardó la otra solicitud.
      await con.query('BEGIN ISOLATION LEVEL READ COMMITTED');
      const resultado = await trabajo(con);
      await con.query('COMMIT');
      return resultado;
    } catch (error) {
      await con.query('ROLLBACK');
      // 40P01 es interbloqueo y 40001 es un cruce que se resuelve repitiendo.
      if (!['40P01', '40001'].includes(codigo(error) ?? '') || intento >= 3) throw error;
    } finally {
      con.release();
    }
  }
}

async function buscarPorClave(con: PoolClient | Pool, compradorId: string, clave: string) {
  const { rows } = await con.query<Pedido>(
    `SELECT ${COLUMNAS} FROM pedidos WHERE comprador_id = $1 AND clave_idempotencia = $2`,
    [compradorId, clave],
  );
  return rows[0];
}

async function buscarPorId(con: PoolClient, id: string) {
  const { rows } = await con.query<Pedido>(`SELECT ${COLUMNAS} FROM pedidos WHERE id = $1`, [id]);
  return rows[0]!;
}

export interface DatosPedido {
  compradorId: string;
  productoId: string;
  cantidad: number;
  /** El precio que vio la persona. Si ya cambió, se le pide confirmar de nuevo. */
  precioVistoCentavos: number;
  claveIdempotencia: string;
}

/**
 * Crea el pedido y aparta las unidades. Si la clave ya se usó, devuelve el pedido
 * guardado con `repetido: true` y no toca el inventario.
 */
export async function crearPedido(pool: Pool, datos: DatosPedido) {
  const { compradorId, productoId, cantidad, precioVistoCentavos, claveIdempotencia } = datos;
  if (!Number.isInteger(cantidad) || cantidad <= 0) {
    throw new ErrorPedido(400, 'Elige al menos una unidad.');
  }
  if (!UUID.test(productoId)) {
    throw new ErrorPedido(404, 'Ese producto ya no está disponible.');
  }
  try {
    return await enTransaccion(pool, async (con) => {
      // Bloquea el producto: dos compradores no pueden apartar las mismas unidades.
      const { rows: productos } = await con.query(
        // Cuenta como inactivo si la cuenta del productor está desactivada.
        `SELECT nombre, unidad, precio_centavos, cantidad_disponible,
                activo AND NOT bloqueado AND EXISTS (SELECT 1 FROM usuarios u
                                    WHERE u.id = productos.productor_id AND u.activo) AS activo
           FROM productos WHERE id = $1 FOR UPDATE`,
        [productoId],
      );
      const previo = await buscarPorClave(con, compradorId, claveIdempotencia);
      if (previo) return { pedido: previo, repetido: true };

      const producto = productos[0];
      if (!producto || !producto.activo) {
        throw new ErrorPedido(404, 'Ese producto ya no está disponible.');
      }
      if (producto.precio_centavos !== precioVistoCentavos) {
        throw new ErrorPedido(409, 'El precio cambió. Revísalo y confirma otra vez.', {
          precio_centavos: producto.precio_centavos,
        });
      }

      if (producto.precio_centavos * cantidad > 2_147_483_647) {
        throw new ErrorPedido(400, 'El pedido es demasiado grande. Baja la cantidad.');
      }

      const apartado = await con.query(
        `UPDATE productos
            SET cantidad_disponible = cantidad_disponible - $1,
                cantidad_reservada  = cantidad_reservada  + $1
          WHERE id = $2 AND activo = TRUE AND cantidad_disponible >= $1`,
        [cantidad, productoId],
      );
      if (apartado.rowCount === 0) {
        const quedan: number = producto.cantidad_disponible;
        throw new ErrorPedido(409, `Solo quedan ${quedan}. Cambia la cantidad.`, { disponible: quedan });
      }

      const id = randomUUID();
      await con.query(
        `INSERT INTO pedidos (id, comprador_id, producto_id, nombre_producto, unidad,
           precio_unitario_centavos, cantidad, total_centavos, clave_idempotencia)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)`,
        [
          id,
          compradorId,
          productoId,
          producto.nombre,
          producto.unidad,
          producto.precio_centavos,
          cantidad,
          producto.precio_centavos * cantidad,
          claveIdempotencia,
        ],
      );
      return { pedido: await buscarPorId(con, id), repetido: false };
    });
  } catch (error) {
    // La misma clave llegó dos veces a la vez con productos distintos: gana la primera.
    if (codigo(error) === '23505') {
      const previo = await buscarPorClave(pool, compradorId, claveIdempotencia);
      if (previo) return { pedido: previo, repetido: true };
    }
    throw error;
  }
}

/**
 * El productor confirma, rechaza o entrega un pedido de sus productos.
 * Repetir el mismo cambio no mueve el inventario dos veces.
 */
export async function cambiarEstado(
  pool: Pool,
  datos: { pedidoId: string; productorId: string; estado: NuevoEstado },
) {
  const { pedidoId, productorId, estado } = datos;
  const cambio = CAMBIOS[estado];
  if (!UUID.test(pedidoId)) throw new ErrorPedido(404, 'No encontramos ese pedido.');
  return enTransaccion(pool, async (con) => {
    const { rows: propios } = await con.query(
      `SELECT p.producto_id, p.cantidad
         FROM pedidos p JOIN productos pr ON pr.id = p.producto_id
        WHERE p.id = $1 AND pr.productor_id = $2`,
      [pedidoId, productorId],
    );
    const propio = propios[0];
    // Un pedido ajeno se responde igual que uno que no existe.
    if (!propio) throw new ErrorPedido(404, 'No encontramos ese pedido.');

    // Mismo orden de bloqueo que al crear (primero el producto) para evitar interbloqueos.
    await con.query('SELECT id FROM productos WHERE id = $1 FOR UPDATE', [propio.producto_id]);

    const actualizado = await con.query(
      'UPDATE pedidos SET estado = $1 WHERE id = $2 AND estado = $3',
      [estado, pedidoId, cambio.desde],
    );
    if (actualizado.rowCount === 0) {
      const actual = await buscarPorId(con, pedidoId);
      if (actual.estado === estado) return actual;
      throw new ErrorPedido(409, `Un pedido ${actual.estado} no puede pasar a ${estado}.`);
    }
    await con.query(
      `UPDATE productos
          SET cantidad_disponible = cantidad_disponible + $1,
              cantidad_reservada  = cantidad_reservada  + $2
        WHERE id = $3`,
      [cambio.disponible * propio.cantidad, cambio.reservada * propio.cantidad, propio.producto_id],
    );
    return buscarPorId(con, pedidoId);
  });
}
