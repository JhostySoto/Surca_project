import { Router } from 'express';
import type { Pool } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { requierePerfil, requiereSesion, usuarioDe, type Usuario } from '../middleware/sesion.js';
import { limiteEstricto } from '../middleware/limites.js';
import { telefono } from './locales.js';

// Un nombre de persona lleva letras, espacios, apóstrofos, puntos y guiones.
const SOBRA = /[^\p{L}\p{M}' .-]/gu;
// Parentescos, bromas y groserías, sin tildes. La misma lista está en la app
// (lib/data/control_repartidor.dart).
const NO_SON_NOMBRES = new Set(
  (
    'mama papa mami papi mamita papito abuelo abuela abuelito abuelita tio tia hijo hija ' +
    'nombre apellido anonimo nadie fulano fulana mengano zutano admin administrador asdf ' +
    'qwerty lol xd troll bot null undefined jaja jajaja jeje jejeje jiji jijiji jojo puta ' +
    'puto mierda verga pendejo pendeja idiota estupido estupida imbecil huevon cabron culo ' +
    'pene vagina chucha maricon marica perra zorra carajo cojudo longo'
  ).split(' '),
);

const sinTildes = (texto: string) =>
  texto.toLowerCase().replace(/[^ñ]/g, (c) => c.normalize('NFD').replace(/\p{M}/gu, ''));

const nombreCreible = (nombre: string) =>
  !sinTildes(nombre)
    .split(/\s+/)
    .some((parte) => NO_SON_NOMBRES.has(parte.replaceAll('.', '')));

const nombrePersona = z
  .string()
  .trim()
  .min(2)
  .max(120)
  .refine(nombreCreible, 'Revisa tu nombre: no parece real.');

const nuevoPerfil = z.object({
  // Las cuentas de Google pueden traer números o dibujos: se quitan al crear.
  nombre: z
    .string()
    .max(200)
    .transform((n) => n.replace(SOBRA, '').replace(/\s+/g, ' ').trim())
    .pipe(nombrePersona),
  rol: z.enum(['productor', 'comprador', 'repartidor']),
});

// El correo y el rol no se cambian desde aquí.
const cambios = z
  .strictObject({
    // Al cambiarlo se rechaza en vez de limpiarlo.
    nombre: nombrePersona.refine((n) => !n.match(SOBRA)),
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
