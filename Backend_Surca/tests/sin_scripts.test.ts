import { describe, expect, it } from 'vitest';
import request from 'supertest';
import { crearApp } from '../src/app.js';

const app = crearApp({ verificar: async () => ({ uid: 'u', correo: 'u@surca.test', correoVerificado: false }), limitePorMinuto: 1000 });
const enviar = (cuerpo: object) => request(app).post('/api/correos/recuperacion').send(cuerpo);

describe('código malicioso en los datos', () => {
  it('rechaza scripts y etiquetas, también escondidos en listas y claves', async () => {
    for (const cuerpo of [
      { nombre: '<script>alert(1)</script>' },
      { nombre: '"><svg onload=alert(1)>' },
      { nombre: 'JavaScript : alert(1)' },
      { items: [{ nota: '<iframe src=x>' }] },
      { '<img>': 1 },
      { a: { b: { c: { d: { e: { f: { g: { h: 1 } } } } } } } },
    ]) {
      const res = await enviar(cuerpo);
      expect(res.status).toBe(400);
      expect(res.body.mensaje).toContain('código');
    }
  });

  it('deja pasar textos normales', async () => {
    // Sin correo configurado responde 503: el dato ya pasó el filtro.
    const res = await enviar({ correo: 'ana@surca.test', nota: 'Tomates <3, precio < 2 dólares & "frescos"' });
    expect(res.status).toBe(503);
  });
});
