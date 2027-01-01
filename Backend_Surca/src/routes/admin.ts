import { sinCambio014 } from './repartidores.js';
import { Router } from 'express';
import type { Pool, PoolClient } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { limiteEstricto } from '../middleware/limites.js';
import { requierePerfil, requiereSesion, usuarioDe } from '../middleware/sesion.js';

// El administrador vigila el uso de la plataforma. Se le entrega solo lo necesario:
// nunca el teléfono ni el sector de las personas (LOPDP).

const motivo = z.string().trim().max(200).default('');
const cambioCuenta = z.object({ activo: z.boolean(), motivo });
const cambioRol = z.strictObject({ rol: z.enum(['comprador', 'productor', 'repartidor', 'admin']) });
const cambioProducto = z.object({ bloqueado: z.boolean(), motivo });

const decisionFoto = z.object({ decision: z.enum(['aprobar', 'rechazar', 'bloquear']) });

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const cambioRevision = z.strictObject({
  decision: z.enum(['aprobado', 'rechazado']),
  motivo: z.string().trim().max(200).default(''),
});

/** Libras que tiene una unidad de peso; NULL para atado, cubeta, litro o unidad. */
const enLibras = (columna: string) =>
  `(CASE ${columna} WHEN 'libra' THEN 1 WHEN 'kilo' THEN 2.20462 WHEN 'quintal' THEN 100 END)`;

export function adminRouter(pool: Pool, verificar: VerificarToken) {
  const router = Router();
  // Todas las rutas de /admin exigen el rol, que sale de la base.
  router.use('/admin', requiereSesion(verificar), requierePerfil(pool, 'admin'));
  const freno = limiteEstricto(30);

  /** Activos son los aprobados que están disponibles. */
  const contarRepartidores = async () => {
    const contar = (aprobado: string) =>
      pool.query(`SELECT count(*)::int AS total,
                         count(*) FILTER (WHERE u.activo AND coalesce(r.disponible, true)${aprobado})::int AS activos
                    FROM usuarios u LEFT JOIN repartidores r ON r.usuario_id = u.id
                   WHERE u.rol = 'repartidor'`);
    try {
      return await contar(` AND r.revision = 'aprobado'`);
    } catch (error) {
      if (!sinCambio014(error)) throw error;
      return contar('');
    }
  };

  router.get('/admin/resumen', async (_req, res) => {
    const [cuentas, productos, pedidos, masPedidos, repartidores] = await Promise.all([
      pool.query(`SELECT count(*) FILTER (WHERE rol = 'productor')::int AS productores,
                         count(*) FILTER (WHERE rol = 'comprador')::int AS compradores FROM usuarios`),
      pool.query(`SELECT count(*) FILTER (WHERE activo AND NOT bloqueado)::int AS publicados,
                         count(*) FILTER (WHERE bloqueado)::int AS ocultos
                    FROM productos WHERE presentacion_de IS NULL`),
      pool.query(`SELECT estado, count(*)::int AS cantidad, sum(total_centavos)::bigint AS total
                    FROM pedidos GROUP BY estado`),
      // Libras, kilos y quintales del mismo producto se suman en libras.
      pool.query(`SELECT nombre_producto AS producto,
                         CASE WHEN ${enLibras('unidad')} IS NULL THEN unidad ELSE 'libra' END AS unidad,
                         round(sum(cantidad * COALESCE(${enLibras('unidad')}, 1)))::int AS cantidad
                    FROM pedidos WHERE estado <> 'rechazado'
                   GROUP BY 1, 2 ORDER BY 3 DESC LIMIT 5`),
      contarRepartidores(),
    ]);
    const porEstado = { enviado: 0, confirmado: 0, rechazado: 0, entregado: 0 };
    let totalEntregado = 0;
    for (const fila of pedidos.rows) {
      porEstado[fila.estado as keyof typeof porEstado] = fila.cantidad;
      if (fila.estado === 'entregado') totalEntregado = Number(fila.total);
    }
    res.json({
      productores: cuentas.rows[0].productores,
      compradores: cuentas.rows[0].compradores,
      productos_publicados: productos.rows[0].publicados,
      productos_ocultos: productos.rows[0].ocultos,
      pedidos: porEstado,
      total_entregado_centavos: totalEntregado,
      mas_pedidos: masPedidos.rows,
      repartidores: repartidores.rows[0].total,
      repartidores_activos: repartidores.rows[0].activos,
    });
  });

  router.get('/admin/usuarios', async (_req, res) => {
    const { rows } = await pool.query(
      `SELECT u.id, u.nombre, u.correo, u.rol, u.activo, u.creado_en,
              CASE WHEN l.usuario_id IS NOT NULL THEN json_build_object('nombre_local', l.nombre_local,
                'tipo', l.tipo, 'origen', l.origen, 'historia', l.historia) END AS local
         FROM usuarios u LEFT JOIN locales l ON l.usuario_id = u.id
        ORDER BY u.creado_en DESC LIMIT 500`,
    );
    // Las estrellas de productores (cambio 010) y repartidores (cambio 015).
    const promedios = async (columna: 'productor_id' | 'repartidor_id', tabla: string) =>
      pool
        .query(
          `SELECT ${columna} AS usuario_id, round(avg(estrellas), 1)::float AS estrellas,
                  count(*)::int AS opiniones FROM ${tabla} GROUP BY ${columna}`,
        )
        .then((r) => r.rows)
        .catch((error: { code?: string }) => {
          if (error.code !== '42P01') throw error;
          return [];
        });
    const estrellas = [
      ...(await promedios('productor_id', 'calificaciones')),
      ...(await promedios('repartidor_id', 'calificaciones_repartidor')),
    ];
    const porCuenta = new Map(estrellas.map((e) => [e.usuario_id, e]));
    res.json(
      rows.map((u) => {
        const e = porCuenta.get(u.id);
        return e ? { ...u, estrellas: e.estrellas, opiniones: e.opiniones } : u;
      }),
    );
  });

  router.get('/admin/productos', async (_req, res) => {
    const { rows } = await pool.query(
      `SELECT p.id, p.productor_id, p.nombre, p.categoria, p.precio_centavos, p.unidad, p.cantidad_disponible,
              COALESCE(l.nombre_local, u.nombre) AS productor, p.activo AS publicado,
              p.bloqueado, p.creado_en,
              COALESCE('/fotos/' || p.foto_id, p.imagen_clave, '') AS imagen
         FROM productos p JOIN usuarios u ON u.id = p.productor_id
         LEFT JOIN locales l ON l.usuario_id = u.id
        WHERE p.presentacion_de IS NULL ORDER BY p.creado_en DESC LIMIT 500`,
    );
    res.json(rows);
  });

  router.get('/admin/pedidos', async (_req, res) => {
    const { rows } = await pool.query(
      `SELECT p.id, p.nombre_producto AS producto, p.unidad, p.cantidad, p.total_centavos,
              p.estado, p.creado_en, c.nombre AS comprador, v.id AS productor_id,
              COALESCE(l.nombre_local, v.nombre) AS productor
         FROM pedidos p
         JOIN usuarios c ON c.id = p.comprador_id
         JOIN productos pr ON pr.id = p.producto_id
         JOIN usuarios v ON v.id = pr.productor_id
         LEFT JOIN locales l ON l.usuario_id = v.id
        ORDER BY p.creado_en DESC LIMIT 500`,
    );
    res.json(rows);
  });

  router.get('/admin/acciones', async (_req, res) => {
    const { rows } = await pool.query(
      `SELECT a.id, a.accion, a.motivo, a.creado_en, quien.nombre AS admin,
              COALESCE(u.nombre, p.nombre, '') AS objetivo
         FROM acciones_admin a
         JOIN usuarios quien ON quien.id = a.admin_id
         LEFT JOIN usuarios u ON u.id = a.objetivo_id
         LEFT JOIN productos p ON p.id = a.objetivo_id
        ORDER BY a.creado_en DESC LIMIT 500`,
    );
    res.json(rows);
  });

  router.get('/admin/repartidores', async (_req, res) => {
    try {
      const { rows } = await pool.query(
        `SELECT u.id, u.nombre, u.correo, u.telefono, u.sector, u.activo, u.creado_en,
                coalesce(r.vehiculo, '') AS vehiculo, coalesce(r.placa, '') AS placa,
                coalesce(r.licencia, false) AS licencia, coalesce(r.cedula, '') AS cedula,
                coalesce(r.revision, 'pendiente') AS revision, coalesce(r.revision_motivo, '') AS revision_motivo,
                ARRAY(SELECT d.documento::text FROM documentos_repartidor d
                       WHERE d.usuario_id = u.id ORDER BY d.documento) AS documentos
           FROM usuarios u LEFT JOIN repartidores r ON r.usuario_id = u.id
          WHERE u.rol = 'repartidor' ORDER BY u.creado_en DESC LIMIT 500`,
      );
      res.json(rows);
    } catch (error) {
      if (!sinCambio014(error)) throw error;
      res.json([]);
    }
  });

  // Fotos de evidencia: datos personales, solo para el administrador y sin caché.
  router.get('/admin/repartidores/:id/documentos/:documento', async (req, res) => {
    const id = idDe(req.params.id);
    const { rows } = await pool.query(
      'SELECT datos, tipo FROM documentos_repartidor WHERE usuario_id = $1 AND documento = $2',
      [id, String(req.params.documento)],
    );
    if (!rows[0]) throw new ErrorApi(404, 'No encontramos esa foto.');
    res.set({
      'Content-Type': rows[0].tipo,
      'Cache-Control': 'private, no-store',
      'Cross-Origin-Resource-Policy': 'cross-origin',
    });
    res.send(rows[0].datos);
  });

  router.patch('/admin/repartidores/:id/revision', freno, async (req, res) => {
    const datos = cambioRevision.parse(req.body);
    const id = idDe(req.params.id);
    const aprobado = datos.decision === 'aprobado';
    if (!aprobado) exigirMotivo(datos.motivo);
    const motivo = aprobado ? '' : datos.motivo;
    await conRegistro(async (con) => {
      const { rows } = await con.query('SELECT rol FROM usuarios WHERE id = $1 FOR UPDATE', [id]);
      if (rows[0]?.rol !== 'repartidor') throw new ErrorApi(404, 'No encontramos ese repartidor.');
      const antes = await con.query('SELECT revision FROM repartidores WHERE usuario_id = $1', [id]);
      // Repetir el envío no anota dos veces.
      if (antes.rows[0]?.revision === datos.decision) return;
      await con.query(
        `INSERT INTO repartidores (usuario_id, revision, revision_motivo, revisado_en, disponible)
         VALUES ($1, $2, $3, now(), $4)
         ON CONFLICT (usuario_id) DO UPDATE SET
           revision = $2, revision_motivo = $3, revisado_en = now(), disponible = $4`,
        [id, datos.decision, motivo, aprobado],
      );
      await anotar(con, usuarioDe(req).id, aprobado ? 'aprobar_repartidor' : 'rechazar_repartidor', id, motivo);
    });
    res.json({ id, revision: datos.decision });
  });

  // Lo que estimó el modelo de AI_Surca para las semanas que todavía no llegan.
  router.get('/admin/ia', async (_req, res) => {
    const { rows } = await pool.query(
      `SELECT p.id AS producto_id, p.nombre AS producto, COALESCE(l.nombre_local, u.nombre) AS productor,
              p.unidad, p.precio_centavos,
              -- Lo que hay en la unidad principal, más la otra presentación si es de peso.
              p.cantidad_disponible + COALESCE((
                SELECT floor(s.cantidad_disponible * ${enLibras('s.unidad')} / ${enLibras('p.unidad')})::int
                  FROM productos s WHERE s.presentacion_de = p.id), 0) AS disponible,
              to_char(e.semana_inicio, 'YYYY-MM-DD') AS semana_inicio,
              e.cantidad_estimada::float AS cantidad, e.es_simulado
         FROM estimaciones e
         JOIN productos p ON p.id = e.producto_id
         JOIN usuarios u ON u.id = p.productor_id
         LEFT JOIN locales l ON l.usuario_id = u.id
        WHERE e.semana_inicio > current_date AND p.activo
        ORDER BY p.nombre, p.id, e.semana_inicio LIMIT 500`,
    );
    res.json(rows);
  });

  router.get('/admin/alertas', async (_req, res) => {
    try {
      const { rows } = await pool.query(
        `SELECT a.id, p.nombre AS producto, COALESCE(l.nombre_local, u.nombre) AS productor,
                p.productor_id, a.motivo, a.puntaje, '/fotos/' || a.foto_id AS imagen, a.creado_en
           FROM alertas_contenido a
           JOIN productos p ON p.id = a.producto_id
           JOIN usuarios u ON u.id = p.productor_id
           LEFT JOIN locales l ON l.usuario_id = u.id
          WHERE a.estado = 'pendiente' AND a.foto_id IS NOT NULL
          ORDER BY a.creado_en LIMIT 100`,
      );
      res.json(rows);
    } catch (error) {
      // Mientras no se aplique el cambio 009 la tabla no existe: no hay alertas.
      if ((error as { code?: string }).code !== '42P01') throw error;
      res.json([]);
    }
  });

  /** El cambio y su anotación entran juntos o ninguno. */
  async function conRegistro(trabajo: (con: PoolClient) => Promise<void>) {
    const con = await pool.connect();
    try {
      await con.query('BEGIN');
      await trabajo(con);
      await con.query('COMMIT');
    } catch (error) {
      await con.query('ROLLBACK');
      throw error;
    } finally {
      con.release();
    }
  }

  const anotar = (con: PoolClient, adminId: string, accion: string, objetivo: string, porQue: string) =>
    con.query('INSERT INTO acciones_admin (admin_id, accion, objetivo_id, motivo) VALUES ($1, $2, $3, $4)', [
      adminId,
      accion,
      objetivo,
      porQue,
    ]);

  /** Quitar algo a alguien exige decir por qué. */
  const exigirMotivo = (texto: string) => {
    if (texto.length < 3) throw new ErrorApi(400, 'Escribe el motivo.');
  };

  const idDe = (valor: unknown) => {
    if (typeof valor !== 'string' || !UUID.test(valor)) throw new ErrorApi(404, 'No lo encontramos.');
    return valor;
  };

  router.patch('/admin/usuarios/:id', freno, async (req, res) => {
    const datos = cambioCuenta.parse(req.body);
    const id = idDe(req.params.id);
    if (!datos.activo) exigirMotivo(datos.motivo);
    await conRegistro(async (con) => {
      const { rows } = await con.query('SELECT rol, activo FROM usuarios WHERE id = $1 FOR UPDATE', [id]);
      if (!rows[0]) throw new ErrorApi(404, 'No encontramos esa cuenta.');
      const soySuper = usuarioDe(req).rol === 'superadmin';
      if (rows[0].rol === 'superadmin' || (rows[0].rol === 'admin' && !soySuper)) {
        throw new ErrorApi(403, 'Una cuenta de administrador no se cambia aquí.');
      }
      // Repetir el envío no anota dos veces.
      if (rows[0].activo === datos.activo) return;
      await con.query('UPDATE usuarios SET activo = $1 WHERE id = $2', [datos.activo, id]);
      await anotar(con, usuarioDe(req).id, datos.activo ? 'activar_cuenta' : 'desactivar_cuenta', id, datos.motivo);
    });
    res.json({ id, activo: datos.activo });
  });

  // Solo el superadministrador reparte roles. Ese rol se da desde la consola, nunca aquí.
  router.patch('/admin/usuarios/:id/rol', freno, async (req, res) => {
    const yo = usuarioDe(req);
    if (yo.rol !== 'superadmin') throw new ErrorApi(403, 'Solo el superadministrador cambia roles.');
    const { rol } = cambioRol.parse(req.body);
    const id = idDe(req.params.id);
    await conRegistro(async (con) => {
      const { rows } = await con.query('SELECT rol FROM usuarios WHERE id = $1 FOR UPDATE', [id]);
      if (!rows[0]) throw new ErrorApi(404, 'No encontramos esa cuenta.');
      if (rows[0].rol === 'superadmin') throw new ErrorApi(403, 'Esa cuenta no se cambia desde la app.');
      if (rows[0].rol === rol) return;
      // Con historial se mezclarían las ventas, compras o entregas de un rol con otro.
      const usada = await con.query(
        `SELECT EXISTS (SELECT 1 FROM productos WHERE productor_id = $1)
             OR EXISTS (SELECT 1 FROM pedidos WHERE comprador_id = $1 OR repartidor_id = $1) AS si`,
        [id],
      );
      if (usada.rows[0].si) {
        throw new ErrorApi(409, 'Esa cuenta ya tiene productos, pedidos o entregas: no se le cambia el rol.');
      }
      // Se cierra su sesión para que entre de nuevo con el rol nuevo.
      await con.query('UPDATE usuarios SET rol = $2, sesion_cerrada_en = now() WHERE id = $1', [id, rol]);
      await anotar(con, yo.id, 'cambiar_rol', id, `De ${rows[0].rol} a ${rol}`);
    });
    res.json({ id, rol });
  });

  router.patch('/admin/productos/:id', freno, async (req, res) => {
    const datos = cambioProducto.parse(req.body);
    const id = idDe(req.params.id);
    if (datos.bloqueado) exigirMotivo(datos.motivo);
    await conRegistro(async (con) => {
      const { rows } = await con.query(
        'SELECT bloqueado FROM productos WHERE id = $1 AND presentacion_de IS NULL FOR UPDATE',
        [id],
      );
      if (!rows[0]) throw new ErrorApi(404, 'No encontramos ese producto.');
      if (rows[0].bloqueado === datos.bloqueado) return;
      // Alcanza también a la otra presentación.
      await con.query('UPDATE productos SET bloqueado = $1 WHERE id = $2 OR presentacion_de = $2', [
        datos.bloqueado,
        id,
      ]);
      await anotar(con, usuarioDe(req).id, datos.bloqueado ? 'ocultar_producto' : 'mostrar_producto', id, datos.motivo);
    });
    res.json({ id, bloqueado: datos.bloqueado });
  });

  router.patch('/admin/alertas/:id', freno, async (req, res) => {
    const { decision } = decisionFoto.parse(req.body);
    const id = idDe(req.params.id);
    const admin = usuarioDe(req).id;
    await conRegistro(async (con) => {
      const { rows } = await con.query(
        `SELECT a.producto_id, a.foto_id, a.estado, a.estaba_bloqueado, p.productor_id
           FROM alertas_contenido a JOIN productos p ON p.id = a.producto_id
          WHERE a.id = $1 FOR UPDATE OF a`,
        [id],
      );
      const alerta = rows[0];
      if (!alerta) throw new ErrorApi(404, 'No encontramos esa alerta.');
      // Repetir el envío no decide ni anota dos veces.
      if (alerta.estado !== 'pendiente') return;
      const aprobada = decision === 'aprobar';
      await con.query(
        'UPDATE alertas_contenido SET estado = $2, decidido_por = $3, decidido_en = now() WHERE id = $1',
        [id, aprobada ? 'aprobada' : 'rechazada', admin],
      );
      // Una foto rechazada se borra; el producto queda sin ella y se puede subir otra.
      if (!aprobada) await con.query('DELETE FROM fotos WHERE id = $1', [alerta.foto_id]);
      await con.query('UPDATE productos SET bloqueado = $1 WHERE id = $2 OR presentacion_de = $2', [
        alerta.estaba_bloqueado,
        alerta.producto_id,
      ]);
      const porQue = aprobada ? '' : 'Foto sospechosa';
      await anotar(con, admin, aprobada ? 'aprobar_producto' : 'rechazar_producto', alerta.producto_id, porQue);
      if (decision === 'bloquear') {
        const cuenta = await con.query(
          `UPDATE usuarios SET activo = FALSE WHERE id = $1 AND activo AND rol <> 'admin'`,
          [alerta.productor_id],
        );
        if (cuenta.rowCount) await anotar(con, admin, 'desactivar_cuenta', alerta.productor_id, porQue);
      }
    });
    res.json({ id, decision });
  });

  return router;
}
