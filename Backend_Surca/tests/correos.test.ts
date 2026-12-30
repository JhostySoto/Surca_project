import { existsSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import request from 'supertest';
import { crearApp } from '../src/app.js';
import { correoRecuperacion, correoVerificacion } from '../src/services/plantillas_correo.js';

// Sesiones inventadas: el token dice quién es.
const verificar = async (token: string) => {
  if (token !== 'nuevo' && token !== 'activo') throw new Error('no');
  return { uid: token, correo: `${token}@surca.test`, correoVerificado: token === 'activo' };
};

function preparar() {
  const enviados: string[] = [];
  const app = crearApp({
    verificar,
    correos: {
      verificacion: async (correo) => void enviados.push(`verificacion ${correo}`),
      recuperacion: async (correo) => void enviados.push(`recuperacion ${correo}`),
    },
  });
  return { app, enviados };
}

describe('correos de la cuenta', () => {
  it('manda la verificación al correo del token, no al que pida la app', async () => {
    const { app, enviados } = preparar();
    const res = await request(app)
      .post('/api/correos/verificacion')
      .set('authorization', 'Bearer nuevo')
      .send({ correo: 'otro@surca.test' });
    expect(res.status).toBe(200);
    expect(enviados).toEqual(['verificacion nuevo@surca.test']);
  });

  it('no manda nada sin sesión ni a un correo ya verificado', async () => {
    const { app, enviados } = preparar();
    expect((await request(app).post('/api/correos/verificacion')).status).toBe(401);
    expect((await request(app).post('/api/correos/verificacion').set('authorization', 'Bearer activo')).status).toBe(200);
    expect(enviados).toEqual([]);
  });

  it('recupera la contraseña y frena a quien insiste con el mismo correo', async () => {
    const { app, enviados } = preparar();
    const pedir = () => request(app).post('/api/correos/recuperacion').send({ correo: 'Ana@surca.test' });
    for (let i = 0; i < 3; i++) expect((await pedir()).status).toBe(200);
    expect((await pedir()).status).toBe(429);
    expect(enviados).toEqual(Array(3).fill('recuperacion ana@surca.test'));
  });

  it('rechaza un correo mal escrito', async () => {
    const { app } = preparar();
    expect((await request(app).post('/api/correos/recuperacion').send({ correo: 'ana' })).status).toBe(400);
  });

  it('sin configurar responde 503 para que la app use Firebase', async () => {
    const res = await request(crearApp({ verificar })).post('/api/correos/recuperacion').send({ correo: 'ana@surca.test' });
    expect(res.status).toBe(503);
  });

  it('el diseño lleva el enlace y no deja colar HTML en el nombre', () => {
    const enlace = 'https://ejemplo.surca.test/a?x=1&y=2';
    for (const correo of [correoVerificacion(enlace, '<b>Ana</b>'), correoRecuperacion(enlace)]) {
      expect(correo.html).toContain('x=1&#38;y=2');
      expect(correo.texto).toContain(enlace);
      expect(correo.html).not.toContain('<b>Ana</b>');
      // Cada dibujo que pide el HTML existe y se adjunta.
      for (const nombre of correo.imagenes) {
        expect(correo.html).toContain(`cid:${nombre}`);
        expect(existsSync(new URL(`../recursos/${nombre}.png`, import.meta.url))).toBe(true);
      }
    }
  });
});
