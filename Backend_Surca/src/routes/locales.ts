import { Router } from 'express';
import type { Pool } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { limiteEstricto } from '../middleware/limites.js';
import { requierePerfil, requiereSesion, usuarioDe } from '../middleware/sesion.js';

export const telefono = z
  .string()
  .trim()
  .max(16)
  .regex(/^[0-9+ ()-]*$/, 'El teléfono solo lleva números.');

// Los largos son los mismos que permite la app.
const local = z.object({
  nombre_local: z.string().trim().min(2).max(28),
  tipo: z.enum(['Finca', 'Hacienda', 'Granja', 'Huerto', 'Otro']),
  origen: z.string().trim().min(2).max(30),
  historia: z.string().trim().max(240).default(''),
  telefono: telefono.default(''),
});

const COLUMNAS = 'l.usuario_id AS id, l.nombre_local, l.tipo, l.origen, l.historia, l.telefono, to_jsonb(l)->>\'historia_en\' AS historia_en';

export function localesRouter(pool: Pool, verificar: VerificarToken) {
  const router = Router();
  const sesion = requiereSesion(verificar);
  const cualquiera = requierePerfil(pool);
  const productor = requierePerfil(pool, 'productor');
  const freno = limiteEstricto(20);

  const leer = async (id: string) =>
    (await pool.query(`SELECT ${COLUMNAS} FROM locales l WHERE l.usuario_id = $1`, [id])).rows[0];

  router.get('/productores', sesion, cualquiera, async (_req, res) => {
    const { rows } = await pool.query(
      `SELECT ${COLUMNAS} FROM locales l JOIN usuarios u ON u.id = l.usuario_id
        WHERE u.activo ORDER BY l.nombre_local LIMIT 500`,
    );
    res.json(rows);
  });

  router.get('/productores/yo', sesion, productor, async (req, res) => {
    const propio = await leer(usuarioDe(req).id);
    if (!propio) throw new ErrorApi(404, 'Todavía no has llenado los datos de tu local.');
    res.json(propio);
  });

  // Crea o reemplaza los datos del local propio.
  router.put('/productores/yo', sesion, productor, freno, async (req, res) => {
    const datos = local.parse(req.body);
    const { id } = usuarioDe(req);
    try {
      await pool.query(
        `INSERT INTO locales (usuario_id, nombre_local, tipo, origen, historia, telefono)
         VALUES ($1, $2, $3, $4, $5, $6)
         ON CONFLICT (usuario_id) DO UPDATE SET nombre_local = EXCLUDED.nombre_local,
           tipo = EXCLUDED.tipo, origen = EXCLUDED.origen, historia = EXCLUDED.historia,
           telefono = EXCLUDED.telefono`,
        [id, datos.nombre_local, datos.tipo, datos.origen, datos.historia, datos.telefono],
      );
    } catch (error) {
      if ((error as { code?: string }).code === '23505') {
        throw new ErrorApi(409, 'Ya hay un local con ese nombre. Prueba otro.');
      }
      throw error;
    }
    res.json(await leer(id));
  });

  return router;
}
