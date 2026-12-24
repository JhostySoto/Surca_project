import { Router } from 'express';
import type { Pool } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { requierePerfil, requiereSesion, usuarioDe, type Usuario } from '../middleware/sesion.js';
import { limiteEstricto } from '../middleware/limites.js';
import { telefono } from './locales.js';

const nuevoPerfil = z.object({
  nombre: z.string().trim().min(1).max(120),
  rol: z.enum(['productor', 'comprador', 'repartidor']),
});

// El correo y el rol no se cambian desde aquí.
const cambios = z
  .strictObject({
    nombre: z.string().trim().min(1).max(120),
    telefono,
    sector: z.string().trim().max(60),
  })
  .partial();

const publico = ({ nombre, correo, rol, telefono, sector }: Usuario) => ({
  nombre,
  correo,
  rol,
  telefono,
  sector,
});

export function usuariosRouter(pool: Pool, verificar: VerificarToken) {
  const router = Router();
  const sesion = requiereSesion(verificar);
  // La app crea y lee el perfil al registrarse, antes de que se abra el enlace del correo.
  const sesionNueva = requiereSesion(verificar, { sinVerificar: true });

  // El identificador y el correo salen del token. Repetirlo devuelve el perfil guardado.
  router.post('/usuarios/perfil', sesionNueva, async (req, res) => {
    const { nombre, rol } = nuevoPerfil.parse(req.body);
    const { uid, correo } = req.sesion!;
    let creado = false;
    try {
      const alta = await pool.query(
        `INSERT INTO usuarios (firebase_uid, nombre, correo, rol) VALUES ($1, $2, $3, $4)
         ON CONFLICT (firebase_uid) DO NOTHING`,
        [uid, nombre, correo, rol],
      );
      creado = alta.rowCount === 1;
    } catch (error) {
      // Choca el índice del correo: ya hay otra cuenta con ese correo.
      if ((error as { code?: string }).code === '23505') {
        throw new ErrorApi(409, 'Ya existe una cuenta con ese correo.');
      }
      throw error;
    }
    const { rows } = await pool.query<Usuario>(
      'SELECT id, nombre, correo, rol, telefono, sector FROM usuarios WHERE firebase_uid = $1',
      [uid],
    );
    res.status(creado ? 201 : 200).json(publico(rows[0]!));
  });

  router.get('/usuarios/yo', sesionNueva, requierePerfil(pool), (req, res) => {
    res.json(publico(usuarioDe(req)));
  });

  // Al cerrar sesión, los tokens de ese ingreso y de los anteriores dejan de servir.
  router.post('/usuarios/salir', sesionNueva, async (req, res) => {
    await pool.query('UPDATE usuarios SET sesion_cerrada_en = now() WHERE firebase_uid = $1', [req.sesion!.uid]);
    res.status(204).end();
  });

  router.patch('/usuarios/yo', sesion, requierePerfil(pool), limiteEstricto(20), async (req, res) => {
    const datos = Object.entries(cambios.parse(req.body));
    if (datos.length === 0) throw new ErrorApi(400, 'No hay nada que cambiar.');
    // Los nombres de columna salen del esquema de arriba, no de lo que escribe la persona.
    const asignaciones = datos.map(([columna], i) => `${columna} = $${i + 2}`).join(', ');
    const { rows } = await pool.query<Usuario>(
      `UPDATE usuarios SET ${asignaciones} WHERE id = $1
       RETURNING id, nombre, correo, rol, telefono, sector`,
      [usuarioDe(req).id, ...datos.map(([, valor]) => valor)],
    );
    res.json(publico(rows[0]!));
  });

  return router;
}
