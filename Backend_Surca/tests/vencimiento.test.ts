import type { Pool } from 'pg';
import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { crearApp } from '../src/app.js';
import { sesionVencida } from '../src/middleware/sesion.js';

// Sin base de datos: se simula la fila del usuario. Los datos son inventados.
const AHORA = Date.now();
const hace = (minutos: number) => new Date(AHORA - minutos * 60_000);
const segundos = (fecha: Date) => Math.floor(fecha.getTime() / 1000);

describe('vencimiento de la sesión', () => {
  it('sigue abierta si se usó hace menos de una hora', () => {
    expect(sesionVencida(segundos(hace(300)), hace(59), null, AHORA)).toBe(false);
  });

  it('vence tras una hora sin uso, y vuelve a servir al ingresar otra vez', () => {
    expect(sesionVencida(segundos(hace(300)), hace(61), null, AHORA)).toBe(true);
    expect(sesionVencida(segundos(hace(0)), hace(61), null, AHORA)).toBe(false);
  });

  it('cerrar la sesión anula el ingreso anterior', () => {
    expect(sesionVencida(segundos(hace(10)), hace(1), hace(5), AHORA)).toBe(true);
    expect(sesionVencida(segundos(hace(2)), hace(1), hace(5), AHORA)).toBe(false);
  });

  it('la API responde 401 y no anota actividad', async () => {
    const consultas: string[] = [];
    const pool = {
      query: async (sql: string) => {
        consultas.push(sql);
        return { rows: [{ activo: true, rol: 'comprador', ultima_actividad: hace(90), sesion_cerrada_en: null }] };
      },
    } as unknown as Pool;
    const app = crearApp({
      pool,
      verificar: async () => ({ uid: 'u', correo: 'a@prueba.ec', correoVerificado: true, ingresadoEn: segundos(hace(200)) }),
    });
    const respuesta = await request(app).get('/api/usuarios/yo').auth('x', { type: 'bearer' });
    expect(respuesta.status).toBe(401);
    expect(consultas).toHaveLength(1);
  });

  it('frena a una IP que insiste con tokens que no sirven', async () => {
    const app = crearApp({
      pool: {} as Pool,
      fallosDeSesion: 3,
      verificar: async () => {
        throw new Error('falso');
      },
    });
    const intentar = () => request(app).get('/api/usuarios/yo').auth('x', { type: 'bearer' });
    for (let i = 0; i < 3; i++) expect((await intentar()).status).toBe(401);
    expect((await intentar()).status).toBe(429);
  });
});
