import express from 'express';
import request from 'supertest';
import { describe, expect, it } from 'vitest';
import type { Pool } from 'pg';
import { demandaRouter } from '../src/routes/demanda.js';

const PRODUCTO = '11111111-1111-4111-8111-111111111111';

// Base de mentira con estimaciones inventadas (simuladas).
function app(rol: string) {
  const pool = {
    query: async (sql: string) => {
      if (sql.includes('FROM usuarios')) return { rows: [{ id: 'u1', rol, activo: true }], rowCount: 1 };
      if (sql.startsWith('SELECT 1 FROM productos')) return { rows: [], rowCount: 0 };
      const fila = { id: PRODUCTO, nombre: 'Yuca', unidad: 'libra', disponible: 50, origen_datos: 'simulados', es_simulado: true };
      return { rows: [{ ...fila, semana_inicio: '2027-01-03', cantidad: 30 }, { ...fila, semana_inicio: '2027-01-10', cantidad: 35.5 }] };
    },
  } as unknown as Pool;
  const servidor = express();
  servidor.use(demandaRouter(pool, async () => ({ uid: 'f1', correo: 'a@b.c', correoVerificado: true }) as never));
  servidor.use(((error, _req, res, _next) => void res.status(error.estado ?? error.status ?? 400).end()) as express.ErrorRequestHandler);
  return servidor;
}
const pedir = (rol: string, ruta: string) => request(app(rol)).get(ruta).set('authorization', 'Bearer x');

describe('GET /demanda', () => {
  it('suma las semanas pedidas y dice si alcanza', async () => {
    const r = await pedir('productor', '/demanda?semanas=2');
    expect(r.status).toBe(200);
    expect(r.body.aviso).toContain('simulados');
    expect(r.body.productos[0]).toMatchObject({ total_estimado: 65.5, alcanza: false });
    const una = await pedir('productor', '/demanda?semanas=1');
    expect(una.body.productos[0]).toMatchObject({ total_estimado: 30, alcanza: true });
  });

  it('no deja ver la demanda de un producto ajeno', async () => {
    expect((await pedir('productor', `/demanda?producto=${PRODUCTO}`)).status).toBe(404);
  });

  it('solo es para productores', async () => {
    expect((await pedir('comprador', '/demanda')).status).toBe(403);
  });
});
