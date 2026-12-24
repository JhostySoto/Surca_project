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
const cambioProducto = z.object({ bloqueado: z.boolean(), motivo });

const decisionFoto = z.object({ decision: z.enum(['aprobar', 'rechazar', 'bloquear']) });

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function adminRouter(pool: Pool, verificar: VerificarToken) {
  const router = Router();
  // Todas las rutas de /admin exigen el rol, que sale de la base.
  router.use('/admin', requiereSesion(verificar), requierePerfil(pool, 'admin'));
  const freno = limiteEstricto(30);

  router.get('/admin/resumen', async (_req, res) => {
    const [cuentas, productos, pedidos, masPedidos, repartidores] = await Promise.all([
      pool.query(`SELECT count(*) FILTER (WHERE rol = 'productor')::int AS productores,
                         count(*) FILTER (WHERE rol = 'comprador')::int AS compradores FROM usuarios`),
      pool.query(`SELECT count(*) FILTER (WHERE activo AND NOT bloqueado)::int AS publicados,
                         count(*) FILTER (WHERE bloqueado)::int AS ocultos
                    FROM productos WHERE presentacion_de IS NULL`),
      pool.query(`SELECT estado, count(*)::int AS cantidad, sum(total_centavos)::bigint AS total
                    FROM pedidos GROUP BY estado`),
      pool.query(`SELECT nombre_producto AS producto, unidad, sum(cantidad)::int AS cantidad
                    FROM pedidos WHERE estado <> 'rechazado'
                   GROUP BY nombre_producto, unidad ORDER BY sum(cantidad) DESC LIMIT 5`),
      pool.query(`SELECT count(*)::int AS total,
                         count(*) FILTER (WHERE u.activo AND coalesce(r.disponible, true))::int AS activos
                    FROM usuarios u LEFT JOIN repartidores r ON r.usuario_id = u.id
                   WHERE u.rol = 'repartidor'`),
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
    res.json(rows);
  });

  router.get('/admin/productos', async (_req, res) => {
    const { rows } = await pool.query(
      `SELECT p.id, p.nombre, p.categoria, p.precio_centavos, p.unidad, p.cantidad_disponible,
              COALESCE(l.nombre_local, u.nombre) AS productor, p.activo AS publicado,
              p.bloqueado, p.creado_en
         FROM productos p JOIN usuarios u ON u.id = p.productor_id
         LEFT JOIN locales l ON l.usuario_id = u.id
        WHERE p.presentacion_de IS NULL ORDER BY p.creado_en DESC LIMIT 500`,
    );
    res.json(rows);
  });

  router.get('/admin/pedidos', async (_req, res) => {
    const { rows } = await pool.query(
      `SELECT p.id, p.nombre_producto AS producto, p.unidad, p.cantidad, p.total_centavos,
              p.estado, p.creado_en, c.nombre AS comprador,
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
      if (rows[0].rol === 'admin') throw new ErrorApi(403, 'Una cuenta de administrador no se cambia aquí.');
      // Repetir el envío no anota dos veces.
      if (rows[0].activo === datos.activo) return;
      await con.query('UPDATE usuarios SET activo = $1 WHERE id = $2', [datos.activo, id]);
      await anotar(con, usuarioDe(req).id, datos.activo ? 'activar_cuenta' : 'desactivar_cuenta', id, datos.motivo);
    });
    res.json({ id, activo: datos.activo });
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
