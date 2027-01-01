import express, { Router } from 'express';
import type { Pool } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { requierePerfil, requiereSesion, usuarioDe } from '../middleware/sesion.js';
import { limiteEstricto } from '../middleware/limites.js';
import { imagenDe } from './fotos.js';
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
  cedula: z.string().regex(/^\d{10}$/).optional(),
});

const documento = z.enum(['vehiculo', 'vehiculo2', 'licencia']);

/** Falta aplicar db/014_revision_repartidor.sql: todo sigue como antes, sin revisión. */
export const sinCambio014 = (error: unknown) =>
  ['42703', '42P01'].includes((error as { code?: string }).code ?? '');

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

  /** Cómo va la revisión. Sin el cambio 014 no devuelve nada. */
  const revision = async (id: string) => {
    try {
      const [fila, docs] = await Promise.all([
        pool.query('SELECT revision, revision_motivo FROM repartidores WHERE usuario_id = $1', [id]),
        pool.query('SELECT documento FROM documentos_repartidor WHERE usuario_id = $1 ORDER BY documento', [id]),
      ]);
      return {
        revision: (fila.rows[0]?.revision ?? 'pendiente') as string,
        revision_motivo: (fila.rows[0]?.revision_motivo ?? '') as string,
        documentos: docs.rows.map((d) => d.documento as string),
      };
    } catch (error) {
      if (!sinCambio014(error)) throw error;
      return null;
    }
  };

  /** Lo que cambió hay que volver a revisarlo. */
  const volverARevisar = async (id: string) => {
    try {
      await pool.query(
        `INSERT INTO repartidores (usuario_id) VALUES ($1)
         ON CONFLICT (usuario_id) DO UPDATE SET revision = 'pendiente', revision_motivo = ''`,
        [id],
      );
    } catch (error) {
      if (!sinCambio014(error)) throw error;
    }
  };

  const ficha = async (id: string) => ({ ...(await leer(id)), ...(await revision(id)) });

  router.get('/repartidores/yo', sesion, repartidor, async (req, res) => {
    res.json(await ficha(usuarioDe(req).id));
  });

  // Se puede subir al registrarse, antes de abrir el enlace del correo.
  router.put(
    '/repartidores/yo/documentos/:documento',
    sesion,
    repartidor,
    limiteEstricto(10),
    express.raw({ type: '*/*', limit: 2 * 1024 * 1024 }),
    async (req, res) => {
      const nombre = documento.parse(req.params.documento);
      const { datos, tipo } = imagenDe(req);
      if (tipo === 'image/png') throw new ErrorApi(400, 'Usa una foto JPG, JPEG o WEBP.');
      const { id } = usuarioDe(req);
      try {
        await pool.query(
          `INSERT INTO documentos_repartidor (usuario_id, documento, datos, tipo) VALUES ($1, $2, $3, $4)
           ON CONFLICT (usuario_id, documento) DO UPDATE SET datos = $3, tipo = $4, actualizado_en = now()`,
          [id, nombre, datos, tipo],
        );
      } catch (error) {
        // 23514: falta el cambio 016, que admite la segunda foto del vehículo.
        if (!sinCambio014(error) && (error as { code?: string }).code !== '23514') throw error;
        throw new ErrorApi(503, 'Todavía no se pueden subir las fotos.');
      }
      await volverARevisar(id);
      res.status(204).end();
    },
  );

  router.put('/repartidores/yo', sesion, repartidor, limiteEstricto(20), async (req, res) => {
    const d = datos.parse(req.body);
    const { id } = usuarioDe(req);
    const antes = await leer(id);
    const estaba = await revision(id);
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
    // Aparte: si la base todavía no tiene el cambio 013, lo demás igual se guarda.
    // La cédula se guarda pero la API no la devuelve.
    if (d.cedula) {
      try {
        await pool.query('UPDATE repartidores SET cedula = $2 WHERE usuario_id = $1', [id, d.cedula]);
      } catch (error) {
        if ((error as { code?: string }).code !== '42703') throw error;
        console.warn('Cédula sin guardar: falta aplicar db/013_cedula_repartidor.sql');
      }
    }
    // Otro vehículo u otra placa, o corregir un rechazo, vuelve a revisión.
    const otro = antes.vehiculo !== d.vehiculo || antes.placa !== d.placa;
    if (estaba && (otro || estaba.revision === 'rechazado')) await volverARevisar(id);
    res.json(await ficha(id));
  });

  router.put('/repartidores/yo/disponible', sesion, repartidor, limiteEstricto(20), async (req, res) => {
    const pedido = estado.parse(req.body);
    // Sin aprobación no puede quedar disponible para tomar pedidos.
    const va = await revision(usuarioDe(req).id);
    const disponible = pedido.disponible && (va === null || va.revision === 'aprobado');
    await pool.query(
      `INSERT INTO repartidores (usuario_id, disponible) VALUES ($1, $2)
       ON CONFLICT (usuario_id) DO UPDATE SET disponible = $2`,
      [usuarioDe(req).id, disponible],
    );
    res.json({ disponible });
  });

  return router;
}
