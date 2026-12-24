import { Router } from 'express';
import type { Pool } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { requierePerfil, requiereSesion, usuarioDe } from '../middleware/sesion.js';
import { limiteEstricto } from '../middleware/limites.js';
import { telefono } from './locales.js';

const datos = z.strictObject({
  telefono,
  sector: z.string().trim().max(60),
  vehiculo: z.string().trim().max(20),
  cilindraje: z.string().trim().max(8),
  placa: z.string().trim().toUpperCase().max(10),
  // Solo se piden al registrarse; si no vienen se conservan.
  licencia: z.boolean().optional(),
  turnos: z.array(z.enum(['manana', 'tarde', 'noche'])).max(3).optional(),
});

const estado = z.strictObject({ disponible: z.boolean() });

export function repartidoresRouter(pool: Pool, verificar: VerificarToken) {
  const router = Router();
  // Como el perfil: se llena al registrarse, antes de abrir el enlace del correo.
  const sesion = requiereSesion(verificar, { sinVerificar: true });
  const repartidor = requierePerfil(pool, 'repartidor');

  // Cada quien ve y cambia solo lo suyo: el identificador sale del token.
  const leer = async (id: string) =>
    (
      await pool.query(
        `SELECT u.telefono, u.sector,
                coalesce(r.vehiculo, '') AS vehiculo, coalesce(r.cilindraje, '') AS cilindraje,
                coalesce(r.placa, '') AS placa, coalesce(r.licencia, false) AS licencia,
                coalesce(r.turnos, '{}') AS turnos, coalesce(r.disponible, true) AS disponible
           FROM usuarios u LEFT JOIN repartidores r ON r.usuario_id = u.id
          WHERE u.id = $1`,
        [id],
      )
    ).rows[0];

  router.get('/repartidores/yo', sesion, repartidor, async (req, res) => {
    res.json(await leer(usuarioDe(req).id));
  });

  router.put('/repartidores/yo', sesion, repartidor, limiteEstricto(20), async (req, res) => {
    const d = datos.parse(req.body);
    const { id } = usuarioDe(req);
    // Una sola sentencia: se guarda todo o nada.
    await pool.query(
      `WITH cuenta AS (UPDATE usuarios SET telefono = $2, sector = $3 WHERE id = $1)
       INSERT INTO repartidores (usuario_id, vehiculo, cilindraje, placa, licencia, turnos)
       VALUES ($1, $4, $5, $6, coalesce($7, false), coalesce($8::text[], '{}'))
       ON CONFLICT (usuario_id) DO UPDATE SET
         vehiculo = $4, cilindraje = $5, placa = $6,
         licencia = coalesce($7, repartidores.licencia),
         turnos = coalesce($8::text[], repartidores.turnos)`,
      [id, d.telefono, d.sector, d.vehiculo, d.cilindraje, d.placa, d.licencia ?? null, d.turnos ?? null],
    );
    res.json(await leer(id));
  });

  router.put('/repartidores/yo/disponible', sesion, repartidor, limiteEstricto(20), async (req, res) => {
    const { disponible } = estado.parse(req.body);
    await pool.query(
      `INSERT INTO repartidores (usuario_id, disponible) VALUES ($1, $2)
       ON CONFLICT (usuario_id) DO UPDATE SET disponible = $2`,
      [usuarioDe(req).id, disponible],
    );
    res.json({ disponible });
  });

  return router;
}
