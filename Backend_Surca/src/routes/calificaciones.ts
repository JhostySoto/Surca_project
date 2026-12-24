import { Router } from 'express';
import type { Pool } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { limiteEstricto } from '../middleware/limites.js';
import { requierePerfil, requiereSesion, usuarioDe } from '../middleware/sesion.js';

const nueva = z.strictObject({ estrellas: z.number().int().min(1).max(5) });
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

// Mientras no se aplique el cambio 010 la tabla no existe.
const sinTabla = (error: unknown) => (error as { code?: string }).code === '42P01';

// El mismo nombre con el que sale en el catálogo.
const DESDE = `FROM calificaciones c JOIN usuarios u ON u.id = c.productor_id
  LEFT JOIN locales l ON l.usuario_id = u.id`;
const PRODUCTOR = 'COALESCE(l.nombre_local, u.nombre) AS productor';

export function calificacionesRouter(pool: Pool, verificar: VerificarToken) {
  const router = Router();
  const sesion = requiereSesion(verificar);
  const cualquiera = requierePerfil(pool);
  const comprador = requierePerfil(pool, 'comprador');
  const freno = limiteEstricto(20);

  // El promedio de cada productor y lo que puso quien pregunta. Nunca quién puso qué.
  router.get('/calificaciones', sesion, cualquiera, async (req, res) => {
    try {
      const [productores, mias] = await Promise.all([
        pool.query(
          `SELECT ${PRODUCTOR}, round(avg(c.estrellas), 1)::float AS promedio, count(*)::int AS total
             ${DESDE} WHERE u.activo GROUP BY u.id, l.nombre_local`,
        ),
        pool.query(`SELECT ${PRODUCTOR}, c.estrellas ${DESDE} WHERE c.comprador_id = $1`, [usuarioDe(req).id]),
      ]);
      res.json({ productores: productores.rows, mias: mias.rows });
    } catch (error) {
      if (!sinTabla(error)) throw error;
      res.json({ productores: [], mias: [] });
    }
  });

  // Solo se califica con un pedido propio que ya se entregó.
  router.put('/pedidos/:id/calificacion', sesion, comprador, freno, async (req, res) => {
    const { estrellas } = nueva.parse(req.body);
    const id = String(req.params.id);
    const noEsta = () => new ErrorApi(404, 'No encontramos ese pedido.');
    if (!UUID.test(id)) throw noEsta();
    const compradorId = usuarioDe(req).id;
    const { rows } = await pool.query(
      `SELECT p.estado, pr.productor_id FROM pedidos p JOIN productos pr ON pr.id = p.producto_id
        WHERE p.id = $1 AND p.comprador_id = $2`,
      [id, compradorId],
    );
    if (!rows[0]) throw noEsta();
    if (rows[0].estado !== 'entregado') {
      throw new ErrorApi(409, 'Podrás calificar cuando te entreguen el pedido.');
    }
    try {
      await pool.query(
        `INSERT INTO calificaciones (comprador_id, productor_id, pedido_id, estrellas)
         VALUES ($1, $2, $3, $4)
         ON CONFLICT (comprador_id, productor_id)
         DO UPDATE SET estrellas = EXCLUDED.estrellas, pedido_id = EXCLUDED.pedido_id`,
        [compradorId, rows[0].productor_id, id, estrellas],
      );
    } catch (error) {
      if (!sinTabla(error)) throw error;
      throw new ErrorApi(503, 'Las calificaciones todavía no están disponibles.');
    }
    res.json({ estrellas });
  });

  return router;
}
