import { describe, expect, it } from 'vitest';
import express from 'express';
import request from 'supertest';
import { crearApp } from '../src/app.js';
import { limiteEstricto } from '../src/middleware/limites.js';

describe('límite de peticiones', () => {
  it('bloquea con 429 al pasar el límite general', async () => {
    const app = crearApp({ limitePorMinuto: 3 });
    for (let i = 0; i < 3; i++) {
      expect((await request(app).get('/api/salud')).status).toBe(200);
    }
    const res = await request(app).get('/api/salud');
    expect(res.status).toBe(429);
    expect(res.body.mensaje).toContain('Demasiadas peticiones');
  });

  it('el límite estricto cuenta por usuario y no por IP', async () => {
    const app = express();
    app.use((req, _res, next) => {
      (req as { usuarioId?: string }).usuarioId = req.header('x-usuario') ?? undefined;
      next();
    });
    app.post('/pedido', limiteEstricto(2), (_req, res) => {
      res.json({ ok: true });
    });

    await request(app).post('/pedido').set('x-usuario', 'ana');
    await request(app).post('/pedido').set('x-usuario', 'ana');
    expect((await request(app).post('/pedido').set('x-usuario', 'ana')).status).toBe(429);
    // Otro usuario desde la misma IP no se ve afectado.
    expect((await request(app).post('/pedido').set('x-usuario', 'luis')).status).toBe(200);
  });
});
