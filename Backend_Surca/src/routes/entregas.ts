import { Router } from 'express';
import type { Pool, PoolClient } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { limiteEstricto } from '../middleware/limites.js';
import { requierePerfil, requiereSesion, usuarioDe } from '../middleware/sesion.js';
import { cambiarEstado } from '../services/pedidos.js';

// Entregas a domicilio: el comprador dice dónde, el repartidor aprobado toma el pedido
// confirmado y, al entregarlo, se le puede calificar.

const entrega = z.strictObject({
  direccion: z.string().trim().min(5).max(200),
  canton: z.string().trim().min(3).max(60),
  telefono: z.string().regex(/^0\d{9}$/, 'Escribe un celular de 10 números.'),
  pago: z.enum(['al_recibir', 'transferencia']),
});
const opinion = z.strictObject({ estrellas: z.number().int().min(1).max(5) });
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Falta aplicar db/015_entregas.sql: la app sigue como antes. */
export const sinCambio015 = (error: unknown) =>
  ['42703', '42P01'].includes((error as { code?: string }).code ?? '');

const noDisponible = () => new ErrorApi(503, 'Las entregas todavía no están disponibles.');
const noEsta = () => new ErrorApi(404, 'No encontramos ese pedido.');

const idDe = (valor: unknown) => {
  const id = String(valor);
  if (!UUID.test(id)) throw noEsta();
  return id;
};

// Un viaje junta lo que un comprador le pidió a un mismo productor para la misma dirección.
const VIAJE = [
  'comprador_id',
  'entrega_direccion',
  'entrega_canton',
  'entrega_telefono',
  'entrega_pago',
] as const;

const viajes = async (pool: Pool, condicion: string, valores: unknown[]) =>
  (
    await pool.query(
      `SELECT min(p.id::text) AS id,
              json_agg(json_build_object(
                'texto', p.cantidad || 'x ' || p.nombre_producto || ' (' || p.unidad || ')',
                'centavos', p.total_centavos) ORDER BY p.nombre_producto) AS productos,
              COALESCE(l.nombre_local, v.nombre) AS finca, COALESCE(l.origen, '') AS origen,
              p.entrega_direccion AS direccion, p.entrega_canton AS canton,
              p.entrega_pago AS pago, c.nombre AS cliente, p.entrega_telefono AS telefono,
              max(p.entregado_en) AS entregado_en
         FROM pedidos p
         JOIN productos pr ON pr.id = p.producto_id
         JOIN usuarios v ON v.id = pr.productor_id
         LEFT JOIN locales l ON l.usuario_id = v.id
         JOIN usuarios c ON c.id = p.comprador_id
        WHERE ${condicion}
        GROUP BY pr.productor_id, l.nombre_local, l.origen, v.nombre, c.nombre, p.entregado_en,
                 ${VIAJE.map((columna) => `p.${columna}`).join(', ')}
        ORDER BY min(p.creado_en) LIMIT 100`,
      valores,
    )
  ).rows;

async function enTransaccion<T>(pool: Pool, trabajo: (con: PoolClient) => Promise<T>) {
  const con = await pool.connect();
  try {
    await con.query('BEGIN');
    const resultado = await trabajo(con);
    await con.query('COMMIT');
    return resultado;
  } catch (error) {
    await con.query('ROLLBACK');
    throw error;
  } finally {
    con.release();
  }
}

export function entregasRouter(pool: Pool, verificar: VerificarToken) {
  const router = Router();
  const sesion = requiereSesion(verificar);
  const comprador = requierePerfil(pool, 'comprador');
  const repartidor = requierePerfil(pool, 'repartidor');
  const freno = limiteEstricto(40);

  /** La ficha del repartidor; solo aprobado puede ver y tomar pedidos. */
  const ficha = async (con: Pool | PoolClient, id: string) => {
    const { rows } = await con.query(
      `SELECT u.sector, COALESCE(r.revision, 'pendiente') AS revision,
              COALESCE(r.disponible, true) AS disponible
         FROM usuarios u LEFT JOIN repartidores r ON r.usuario_id = u.id
        WHERE u.id = $1`,
      [id],
    );
    return rows[0] as { sector: string; revision: string; disponible: boolean };
  };

  // ---------- Comprador ----------

  router.put('/pedidos/:id/entrega', sesion, comprador, freno, async (req, res) => {
    const d = entrega.parse(req.body);
    const id = idDe(req.params.id);
    const comprador = usuarioDe(req).id;
    try {
      // Con repartidor en camino ya no se puede cambiar la dirección.
      const { rowCount } = await pool.query(
        `UPDATE pedidos
            SET entrega_direccion = $3, entrega_canton = $4, entrega_telefono = $5, entrega_pago = $6
          WHERE id = $1 AND comprador_id = $2 AND repartidor_id IS NULL
            AND estado IN ('enviado', 'confirmado')`,
        [id, comprador, d.direccion, d.canton, d.telefono, d.pago],
      );
      if (rowCount === 0) {
        throw new ErrorApi(409, 'Ya no se puede cambiar la entrega de ese pedido.');
      }
    } catch (error) {
      if (!sinCambio015(error)) throw error;
      throw noDisponible();
    }
    res.status(204).end();
  });

  router.get('/pedidos/entregas', sesion, comprador, async (req, res) => {
    try {
      const { rows } = await pool.query(
        `SELECT p.id AS pedido_id, p.entrega_direccion AS direccion, p.entrega_canton AS canton,
                p.entrega_telefono AS telefono, COALESCE(r.nombre, '') AS repartidor,
                COALESCE(c.estrellas, 0)::int AS estrellas
           FROM pedidos p
           LEFT JOIN usuarios r ON r.id = p.repartidor_id
           LEFT JOIN calificaciones_repartidor c
             ON c.comprador_id = p.comprador_id AND c.repartidor_id = p.repartidor_id
          WHERE p.comprador_id = $1 ORDER BY p.creado_en DESC LIMIT 500`,
        [usuarioDe(req).id],
      );
      res.json({ activo: true, entregas: rows });
    } catch (error) {
      if (!sinCambio015(error)) throw error;
      res.json({ activo: false, entregas: [] });
    }
  });

  router.put('/pedidos/:id/calificacion-repartidor', sesion, comprador, freno, async (req, res) => {
    const { estrellas } = opinion.parse(req.body);
    const id = idDe(req.params.id);
    const comprador = usuarioDe(req).id;
    try {
      const { rows } = await pool.query(
        'SELECT estado, repartidor_id FROM pedidos WHERE id = $1 AND comprador_id = $2',
        [id, comprador],
      );
      if (!rows[0]) throw noEsta();
      if (rows[0].estado !== 'entregado' || !rows[0].repartidor_id) {
        throw new ErrorApi(409, 'Podrás calificar cuando el repartidor te entregue el pedido.');
      }
      await pool.query(
        `INSERT INTO calificaciones_repartidor (comprador_id, repartidor_id, pedido_id, estrellas)
         VALUES ($1, $2, $3, $4)
         ON CONFLICT (comprador_id, repartidor_id)
         DO UPDATE SET estrellas = EXCLUDED.estrellas, pedido_id = EXCLUDED.pedido_id`,
        [comprador, rows[0].repartidor_id, id, estrellas],
      );
    } catch (error) {
      if (!sinCambio015(error)) throw error;
      throw noDisponible();
    }
    res.json({ estrellas });
  });

  // ---------- Repartidor ----------

  router.get('/repartos', sesion, repartidor, async (req, res) => {
    const { id } = usuarioDe(req);
    try {
      const yo = await ficha(pool, id);
      const puede = yo.revision === 'aprobado' && yo.disponible;
      const [disponibles, actual, hechas, nota] = await Promise.all([
        puede
          ? viajes(
              pool,
              `p.estado = 'confirmado' AND p.repartidor_id IS NULL AND p.entrega_direccion <> ''
               AND ($1 = '' OR p.entrega_canton = $1)`,
              [yo.sector],
            )
          : [],
        viajes(pool, `p.estado = 'confirmado' AND p.repartidor_id = $1`, [id]),
        viajes(
          pool,
          `p.estado = 'entregado' AND p.repartidor_id = $1
           AND (p.entregado_en AT TIME ZONE 'America/Guayaquil')::date
               = (now() AT TIME ZONE 'America/Guayaquil')::date`,
          [id],
        ),
        pool.query(
          `SELECT round(avg(estrellas), 1)::float AS estrellas, count(*)::int AS opiniones
             FROM calificaciones_repartidor WHERE repartidor_id = $1`,
          [id],
        ),
      ]);
      res.json({
        activo: true,
        // Antes de tomar el pedido no se entrega ni el nombre ni el celular del comprador.
        disponibles: disponibles.map((v) => ({ ...v, cliente: '', telefono: '' })),
        actual: actual[0] ?? null,
        hechas: hechas.reverse(),
        ...nota.rows[0],
      });
    } catch (error) {
      if (!sinCambio015(error)) throw error;
      res.json({ activo: false });
    }
  });

  router.post('/repartos/:id/tomar', sesion, repartidor, freno, async (req, res) => {
    const pedidoId = idDe(req.params.id);
    const { id } = usuarioDe(req);
    try {
      await enTransaccion(pool, async (con) => {
        // Un repartidor no puede tomar dos viajes a la vez, ni tocando dos veces.
        await con.query('SELECT pg_advisory_xact_lock(hashtext($1))', [id]);
        const yo = await ficha(con, id);
        if (yo.revision !== 'aprobado') {
          throw new ErrorApi(403, 'El administrador todavía no aprueba tu cuenta.');
        }
        if (!yo.disponible) {
          throw new ErrorApi(409, 'Estás inactivo. Actívate para aceptar pedidos.');
        }
        const llevo = await con.query(
          `SELECT 1 FROM pedidos WHERE repartidor_id = $1 AND estado = 'confirmado' LIMIT 1`,
          [id],
        );
        if (llevo.rowCount) {
          throw new ErrorApi(409, 'Termina tu entrega actual para tomar otro pedido.');
        }
        // Si otro lo tomó primero, la condición ya no se cumple y no cambia nada.
        const tomado = await con.query(
          `UPDATE pedidos p SET repartidor_id = $2, tomado_en = now()
             FROM pedidos base
             JOIN productos pb ON pb.id = base.producto_id, productos pr
            WHERE base.id = $1 AND pr.id = p.producto_id AND pr.productor_id = pb.productor_id
              AND ${VIAJE.map((columna) => `p.${columna} = base.${columna}`).join(' AND ')}
              AND p.estado = 'confirmado' AND p.repartidor_id IS NULL AND p.entrega_direccion <> ''`,
          [pedidoId, id],
        );
        if (!tomado.rowCount) throw new ErrorApi(409, 'Otro repartidor ya tomó ese pedido.');
      });
    } catch (error) {
      if (!sinCambio015(error)) throw error;
      throw noDisponible();
    }
    res.status(204).end();
  });

  router.post('/repartos/:id/entregado', sesion, repartidor, freno, async (req, res) => {
    const pedidoId = idDe(req.params.id);
    const { id } = usuarioDe(req);
    try {
      const mio = await pool.query('SELECT 1 FROM pedidos WHERE id = $1 AND repartidor_id = $2', [
        pedidoId,
        id,
      ]);
      if (!mio.rowCount) throw noEsta();
      const { rows } = await pool.query(
        `SELECT p.id, pr.productor_id FROM pedidos p JOIN productos pr ON pr.id = p.producto_id
          WHERE p.repartidor_id = $1 AND p.estado = 'confirmado'`,
        [id],
      );
      // El mismo camino que usa el productor: así el inventario se mueve una sola vez.
      for (const fila of rows) {
        await cambiarEstado(pool, {
          pedidoId: fila.id,
          productorId: fila.productor_id,
          estado: 'entregado',
        });
      }
      await pool.query('UPDATE pedidos SET entregado_en = now() WHERE id = ANY($1::uuid[])', [
        rows.map((fila) => fila.id),
      ]);
    } catch (error) {
      if (!sinCambio015(error)) throw error;
      throw noDisponible();
    }
    res.status(204).end();
  });

  return router;
}
