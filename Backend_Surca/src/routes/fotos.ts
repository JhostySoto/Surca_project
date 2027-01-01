import express, { Router, type Request, type Response } from 'express';
import type { Pool } from 'pg';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { limiteEstricto } from '../middleware/limites.js';
import { requierePerfil, requiereSesion, usuarioDe } from '../middleware/sesion.js';
import { anotarRevision, revisar, type RevisarFoto } from '../services/revision_fotos.js';

const PESO_MAXIMO = 2 * 1024 * 1024;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** El tipo sale de los primeros bytes del archivo, no de lo que diga quien lo envía. */
export function tipoDeImagen(datos: Buffer): string | null {
  if (datos.length < 12) return null;
  if (datos[0] === 0xff && datos[1] === 0xd8 && datos[2] === 0xff) return 'image/jpeg';
  if (datos.subarray(0, 8).equals(Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]))) return 'image/png';
  if (datos.toString('latin1', 0, 4) === 'RIFF' && datos.toString('latin1', 8, 12) === 'WEBP') return 'image/webp';
  return null;
}

export function imagenDe(req: Request): { datos: Buffer; tipo: string } {
  const datos = Buffer.isBuffer(req.body) ? req.body : Buffer.alloc(0);
  const tipo = tipoDeImagen(datos);
  if (!tipo) throw new ErrorApi(400, 'Esa imagen no se puede usar. Elige una foto JPG, PNG o WEBP.');
  return { datos, tipo };
}

function enviar(res: Response, foto: { datos: Buffer; tipo: string }, cache: string) {
  res.set({
    'Content-Type': foto.tipo,
    'Cache-Control': cache,
    'Cross-Origin-Resource-Policy': 'cross-origin',
  });
  res.send(foto.datos);
}

export function fotosRouter(pool: Pool, verificar: VerificarToken, detector?: RevisarFoto) {
  const router = Router();
  const sesion = requiereSesion(verificar);
  // La foto de perfil se puede leer antes de abrir el enlace del correo.
  const sesionNueva = requiereSesion(verificar, { sinVerificar: true });
  const cuerpo = express.raw({ type: '*/*', limit: PESO_MAXIMO });
  const freno = limiteEstricto(20);

  /** Guarda la foto nueva en esa fila y borra la que tenía. */
  async function reemplazar(tabla: 'usuarios' | 'productos', id: string, req: Request) {
    const { datos, tipo } = imagenDe(req);
    // Solo las fotos de productos las ve el público. Se revisa antes de abrir la transacción.
    const revisada = tabla === 'productos' && detector ? { sospecha: await revisar(detector, datos, tipo) } : null;
    const con = await pool.connect();
    try {
      await con.query('BEGIN');
      const antes = await con.query(`SELECT foto_id FROM ${tabla} WHERE id = $1 FOR UPDATE`, [id]);
      const nueva = await con.query('INSERT INTO fotos (datos, tipo) VALUES ($1, $2) RETURNING id', [datos, tipo]);
      await con.query(`UPDATE ${tabla} SET foto_id = $2 WHERE id = $1`, [id, nueva.rows[0].id]);
      if (revisada) await anotarRevision(con, id, nueva.rows[0].id, revisada.sospecha);
      await con.query('DELETE FROM fotos WHERE id = $1', [antes.rows[0]?.foto_id ?? null]);
      await con.query('COMMIT');
      return nueva.rows[0].id as string;
    } catch (error) {
      await con.query('ROLLBACK');
      throw error;
    } finally {
      con.release();
    }
  }

  // La foto de perfil es un dato personal: solo la pide y la cambia su dueño.
  router.put('/usuarios/yo/foto', sesion, requierePerfil(pool), freno, cuerpo, async (req, res) => {
    await reemplazar('usuarios', usuarioDe(req).id, req);
    res.status(204).end();
  });

  router.get('/usuarios/yo/foto', sesionNueva, requierePerfil(pool), async (req, res) => {
    const { rows } = await pool.query(
      'SELECT f.datos, f.tipo FROM usuarios u JOIN fotos f ON f.id = u.foto_id WHERE u.id = $1',
      [usuarioDe(req).id],
    );
    if (!rows[0]) throw new ErrorApi(404, 'Todavía no has subido una foto.');
    enviar(res, rows[0], 'private, no-store');
  });

  router.put('/productos/:id/foto', sesion, requierePerfil(pool, 'productor'), freno, cuerpo, async (req, res) => {
    const id = String(req.params.id);
    const propio = UUID.test(id)
      ? await pool.query('SELECT 1 FROM productos WHERE id = $1 AND productor_id = $2', [id, usuarioDe(req).id])
      : null;
    if (!propio?.rowCount) throw new ErrorApi(404, 'No encontramos ese producto.');
    res.json({ imagen: `/fotos/${await reemplazar('productos', id, req)}` });
  });

  // Sin sesión, como cualquier foto de catálogo. Solo salen las de productos.
  router.get('/fotos/:id', async (req, res) => {
    const id = String(req.params.id);
    const { rows } = UUID.test(id)
      ? await pool.query(
          `SELECT f.datos, f.tipo FROM fotos f
            WHERE f.id = $1 AND EXISTS (SELECT 1 FROM productos p WHERE p.foto_id = f.id)`,
          [id],
        )
      : { rows: [] };
    if (!rows[0]) throw new ErrorApi(404, 'No encontramos esa foto.');
    enviar(res, rows[0], 'public, max-age=86400, immutable');
  });

  return router;
}
