import { Router } from 'express';
import type { Pool } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { requierePerfil, requiereSesion, usuarioDe } from '../middleware/sesion.js';

export const AVISO_DEMANDA =
  'Estimación de referencia: el modelo se entrenó con datos simulados, no con pedidos reales.';

const consulta = z.object({
  producto: z.uuid().or(z.literal('')).default(''),
  semanas: z.coerce.number().int().min(1).max(2).default(2),
});

// Cada productor ve solo lo suyo. La tabla la escribe el script de AI_Surca; aquí solo se lee.
export function demandaRouter(pool: Pool, verificar: VerificarToken) {
  const router = Router();

  router.get('/demanda', requiereSesion(verificar), requierePerfil(pool, 'productor'), async (req, res) => {
    const { producto, semanas } = consulta.parse(req.query);
    const { id } = usuarioDe(req);
    if (producto) {
      const propio = await pool.query('SELECT 1 FROM productos WHERE id = $1 AND productor_id = $2', [producto, id]);
      // Un producto ajeno se responde igual que uno que no existe.
      if (!propio.rowCount) throw new ErrorApi(404, 'No encontramos ese producto.');
    }
    // Solo las semanas que todavía no llegan.
    const { rows } = await pool.query(
      `SELECT p.id, p.nombre, p.unidad, p.cantidad_disponible AS disponible,
              to_char(e.semana_inicio, 'YYYY-MM-DD') AS semana_inicio,
              e.cantidad_estimada::float AS cantidad, e.origen_datos, e.es_simulado,
              to_char(e.generado_en, 'YYYY-MM-DD') AS generado_en
         FROM productos p
         JOIN estimaciones e ON e.producto_id = p.id AND e.semana_inicio > current_date
        WHERE p.productor_id = $1 AND p.activo AND ($2 = '' OR p.id::text = $2)
        ORDER BY p.nombre, p.id, e.semana_inicio`,
      [id, producto],
    );
    const productos = new Map<string, Record<string, unknown> & { semanas: { semana_inicio: string; cantidad: number }[] }>();
    for (const f of rows) {
      let actual = productos.get(f.id);
      if (!actual) {
        actual = {
          producto_id: f.id, nombre: f.nombre, unidad: f.unidad, disponible: f.disponible,
          origen: f.origen_datos, es_simulado: f.es_simulado, generado_en: f.generado_en, semanas: [],
        };
        productos.set(f.id, actual);
      }
      if (actual.semanas.length < semanas) actual.semanas.push({ semana_inicio: f.semana_inicio, cantidad: f.cantidad });
    }
    res.json({
      aviso: AVISO_DEMANDA,
      productos: [...productos.values()].map((p) => {
        const total = Math.round(p.semanas.reduce((suma, s) => suma + s.cantidad, 0) * 100) / 100;
        return { ...p, total_estimado: total, alcanza: (p.disponible as number) >= total };
      }),
    });
  });

  return router;
}
