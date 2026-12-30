import { Router } from 'express';
import type { Pool } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { limiteEstricto } from '../middleware/limites.js';
import { requierePerfil, requiereSesion, usuarioDe } from '../middleware/sesion.js';

const categoria = z.enum(['hortalizas', 'tuberculos', 'legumbres', 'cereales', 'frutas', 'hierbas', 'lacteos', 'huevos', 'carnes', 'cafe', 'dulces', 'otros']);
const nombre = z.string().trim().min(2).max(120);
const precio = z.number().int().min(1).max(100_000_000);
const cantidad = z.number().int().min(0).max(1_000_000);
const unidad = z.string().trim().min(1).max(40);
const descripcion = z.string().trim().max(500);

const nuevoProducto = z
  .object({
    nombre,
    categoria,
    precio_centavos: precio,
    unidad,
    cantidad,
    descripcion: descripcion.default(''),
    // Solo una de las ilustraciones que trae la app; las fotos propias se suben aparte.
    imagen: z.string().max(120).regex(/^assets\/[\w\/-]+\.(png|jpg|webp)$/).optional(),
    // Otra forma de venderlo, con su precio y su cantidad.
    otra_presentacion: z.object({ unidad, precio_centavos: precio, cantidad }).optional(),
    clave_idempotencia: z.string().min(8).max(100),
  })
  .refine((p) => p.otra_presentacion?.unidad !== p.unidad, 'Las dos presentaciones no pueden ser iguales.');

// strict: un campo que no se puede editar (dueño, fechas, existencias) se rechaza.
const cambios = z
  .strictObject({
    nombre,
    categoria,
    precio_centavos: precio,
    unidad,
    descripcion,
    activo: z.boolean(),
  })
  .partial();

const disponibilidad = z.object({ disponible_visto: cantidad, disponible_nuevo: cantidad });

// La imagen es la foto subida o, si eligió una de la app, su ruta.
// Sale el nombre del local; si todavía no lo llenó, el nombre de la cuenta.
const COLUMNAS = `p.id, p.nombre, p.categoria, p.productor_id,
  COALESCE(l.nombre_local, u.nombre) AS productor, p.precio_centavos,
  to_jsonb(p)->>'nombre_en' AS nombre_en, to_jsonb(p)->>'descripcion_en' AS descripcion_en,
  p.unidad, p.descripcion, COALESCE('/fotos/' || p.foto_id, p.imagen_clave, '') AS imagen, p.cantidad_disponible, p.activo, p.bloqueado,
  CASE WHEN o.id IS NOT NULL THEN json_build_object('id', o.id, 'unidad', o.unidad,
    'precio_centavos', o.precio_centavos, 'cantidad_disponible', o.cantidad_disponible)
  END AS otra_presentacion`;
const DESDE = `FROM productos p JOIN usuarios u ON u.id = p.productor_id
  LEFT JOIN locales l ON l.usuario_id = u.id
  LEFT JOIN productos o ON o.presentacion_de = p.id`;

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const noEncontrado = () => new ErrorApi(404, 'No encontramos ese producto.');

export function productosRouter(pool: Pool, verificar: VerificarToken) {
  const router = Router();
  const sesion = requiereSesion(verificar);
  const cualquiera = requierePerfil(pool);
  const productor = requierePerfil(pool, 'productor');
  const frenoEscritura = limiteEstricto(30);

  const leer = async (id: string) =>
    (await pool.query(`SELECT ${COLUMNAS} ${DESDE} WHERE p.id = $1`, [id])).rows[0];

  /** El identificador de la ruta, si es válido y el producto es de quien pregunta. */
  async function propio(id: unknown, productorId: string) {
    if (typeof id !== 'string' || !UUID.test(id)) throw noEncontrado();
    const { rows } = await pool.query(
      'SELECT cantidad_disponible, presentacion_de FROM productos WHERE id = $1 AND productor_id = $2',
      [id, productorId],
    );
    // Un producto ajeno se responde igual que uno que no existe.
    if (!rows[0]) throw noEncontrado();
    const principal = rows[0].presentacion_de as string | null;
    return {
      id,
      disponible: rows[0].cantidad_disponible as number,
      esPresentacion: principal !== null,
      // La respuesta siempre es el producto principal con sus dos formas.
      principal: principal ?? id,
    };
  }

  router.get('/productos', sesion, cualquiera, async (_req, res) => {
    const { rows } = await pool.query(
      `SELECT ${COLUMNAS} ${DESDE} WHERE p.presentacion_de IS NULL AND p.activo AND NOT p.bloqueado AND u.activo ORDER BY p.creado_en DESC LIMIT 500`,
    );
    res.json(rows);
  });

  router.get('/mis-productos', sesion, productor, async (req, res) => {
    const { rows } = await pool.query(
      `SELECT ${COLUMNAS} ${DESDE} WHERE p.productor_id = $1 AND p.presentacion_de IS NULL AND p.activo ORDER BY p.creado_en DESC`,
      [usuarioDe(req).id],
    );
    res.json(rows);
  });

  // Repetir la misma clave devuelve el producto ya publicado, sin crear otro.
  router.post('/productos', sesion, productor, frenoEscritura, async (req, res) => {
    const datos = nuevoProducto.parse(req.body);
    const productorId = usuarioDe(req).id;
    const otra = datos.otra_presentacion;
    // Una sola sentencia: se guardan las dos presentaciones o ninguna.
    const alta = await pool.query(
      `WITH principal AS (
         INSERT INTO productos (productor_id, nombre, categoria, precio_centavos, unidad,
           descripcion, cantidad_disponible, clave_idempotencia, imagen_clave)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $12)
         ON CONFLICT (productor_id, clave_idempotencia) DO NOTHING
         RETURNING id, productor_id, nombre, categoria, descripcion
       ), segunda AS (
         INSERT INTO productos (productor_id, nombre, categoria, precio_centavos, unidad,
           descripcion, cantidad_disponible, clave_idempotencia, presentacion_de)
         SELECT productor_id, nombre, categoria, $10::integer, $9::varchar,
                descripcion, $11::integer, '2:' || id, id
           FROM principal WHERE $9::varchar IS NOT NULL
       )
       SELECT id FROM principal`,
      [
        productorId,
        datos.nombre,
        datos.categoria,
        datos.precio_centavos,
        datos.unidad,
        datos.descripcion,
        datos.cantidad,
        datos.clave_idempotencia,
        otra?.unidad ?? null,
        otra?.precio_centavos ?? null,
        otra?.cantidad ?? null,
        datos.imagen ?? null,
      ],
    );
    const id =
      alta.rows[0]?.id ??
      (
        await pool.query('SELECT id FROM productos WHERE productor_id = $1 AND clave_idempotencia = $2', [
          productorId,
          datos.clave_idempotencia,
        ])
      ).rows[0].id;
    res.status(alta.rows[0] ? 201 : 200).json(await leer(id));
  });

  // Solo cambia lo que llega. La fecha de publicación nunca se toca.
  router.patch('/productos/:id', sesion, productor, frenoEscritura, async (req, res) => {
    const datos = Object.entries(cambios.parse(req.body));
    if (datos.length === 0) throw new ErrorApi(400, 'No hay nada que cambiar.');
    const { id, esPresentacion, principal } = await propio(req.params.id, usuarioDe(req).id);
    if (esPresentacion && datos.some(([c]) => !['precio_centavos', 'unidad'].includes(c))) {
      throw new ErrorApi(400, 'Ese dato se cambia en el producto principal.');
    }
    // Los nombres de columna salen del esquema de arriba, no de lo que escribe la persona.
    const asignaciones = datos.map(([columna], i) => `${columna} = $${i + 2}`).join(', ');
    const con = await pool.connect();
    try {
      await con.query('BEGIN');
      await con.query(`UPDATE productos SET ${asignaciones} WHERE id = $1`, [
        id,
        ...datos.map(([, valor]) => valor),
      ]);
      // La otra presentación comparte nombre, categoría, descripción y si está publicada.
      await con.query(
        `UPDATE productos s SET nombre = p.nombre, categoria = p.categoria,
                descripcion = p.descripcion, activo = p.activo
           FROM productos p WHERE s.presentacion_de = p.id AND p.id = $1`,
        [principal],
      );
      await con.query('COMMIT');
    } catch (error) {
      await con.query('ROLLBACK');
      throw error;
    } finally {
      con.release();
    }
    res.json(await leer(principal));
  });

  // Se envía lo que la persona veía y lo nuevo. Si entre tanto entró un pedido, no se pisa.
  router.post('/productos/:id/disponibilidad', sesion, productor, frenoEscritura, async (req, res) => {
    const { disponible_visto: visto, disponible_nuevo: nuevo } = disponibilidad.parse(req.body);
    const { id, principal } = await propio(req.params.id, usuarioDe(req).id);
    const cambio = await pool.query(
      'UPDATE productos SET cantidad_disponible = $1 WHERE id = $2 AND cantidad_disponible = $3',
      [nuevo, id, visto],
    );
    if (cambio.rowCount === 0) {
      const { disponible } = await propio(id, usuarioDe(req).id);
      // Si ya vale lo pedido, es un envío repetido.
      if (disponible !== nuevo) {
        throw new ErrorApi(409, `Ahora quedan ${disponible}. Revisa y vuelve a guardar.`, { disponible });
      }
    }
    res.json(await leer(principal));
  });

  return router;
}
