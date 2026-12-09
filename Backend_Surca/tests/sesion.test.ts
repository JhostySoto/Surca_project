import { generateKeyPairSync } from 'node:crypto';
import jwt from 'jsonwebtoken';
import type { Pool } from 'pg';
import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { crearApp } from '../src/app.js';
import { crearVerificador } from '../src/auth/firebase.js';

// Claves y cuentas inventadas para las pruebas: no se llama a Google ni a la base.
const par = () =>
  generateKeyPairSync('rsa', {
    modulusLength: 2048,
    publicKeyEncoding: { type: 'spki', format: 'pem' },
    privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
  });
const propias = par();
const ajenas = par();
const PROYECTO = 'proyecto-prueba';
const verificar = crearVerificador(PROYECTO, async () => ({ k1: propias.publicKey }));

interface Cambios {
  clave?: string;
  kid?: string;
  audiencia?: string;
  vence?: number | null;
  datos?: Record<string, unknown>;
}

function token({ clave, kid = 'k1', audiencia = PROYECTO, vence = 600, datos }: Cambios = {}) {
  const ahora = Math.floor(Date.now() / 1000);
  return jwt.sign(
    {
      sub: 'uid-1',
      email: 'ana@prueba.ec',
      email_verified: true,
      aud: audiencia,
      iss: `https://securetoken.google.com/${audiencia}`,
      ...(vence === null ? {} : { exp: ahora + vence }),
      ...datos,
    },
    clave ?? propias.privateKey,
    { algorithm: 'RS256', keyid: kid },
  );
}

describe('verificación del token de Firebase', () => {
  it('acepta un token correcto', async () => {
    await expect(verificar(token())).resolves.toEqual({
      uid: 'uid-1',
      correo: 'ana@prueba.ec',
      correoVerificado: true,
    });
  });

  it.each([
    ['firmado con otra clave', { clave: ajenas.privateKey }],
    ['con una clave desconocida', { kid: 'otra' }],
    ['de otro proyecto', { audiencia: 'otro-proyecto' }],
    ['vencido', { vence: -60 }],
    ['sin vencimiento', { vence: null }],
    ['sin correo', { datos: { email: undefined } }],
  ])('rechaza un token %s', async (_caso, cambios) => {
    await expect(verificar(token(cambios))).rejects.toThrow();
  });

  it('rechaza un texto cualquiera', async () => {
    await expect(verificar('no-es-un-token')).rejects.toThrow();
  });
});

describe('rutas protegidas', () => {
  // Estas respuestas salen antes de consultar la base: si la consulta, falla la prueba.
  const sinBase = {
    query: () => Promise.reject(new Error('No debía consultar la base')),
  } as unknown as Pool;
  const app = crearApp({ pool: sinBase, verificar });

  it.each([
    ['get', '/api/usuarios/yo'],
    ['post', '/api/usuarios/perfil'],
    ['get', '/api/productos'],
    ['get', '/api/mis-productos'],
    ['post', '/api/productos'],
    ['patch', '/api/productos/1'],
    ['post', '/api/productos/1/disponibilidad'],
    ['get', '/api/pedidos'],
    ['post', '/api/pedidos'],
    ['get', '/api/pedidos/recibidos'],
    ['patch', '/api/pedidos/1/estado'],
    ['patch', '/api/usuarios/yo'],
    ['get', '/api/productores'],
    ['get', '/api/productores/yo'],
    ['put', '/api/productores/yo'],
    ['get', '/api/admin/resumen'],
    ['get', '/api/admin/usuarios'],
    ['get', '/api/admin/productos'],
    ['get', '/api/admin/pedidos'],
    ['get', '/api/admin/acciones'],
    ['patch', '/api/admin/usuarios/1'],
    ['patch', '/api/admin/productos/1'],
  ] as const)('%s %s sin sesión responde 401', async (metodo, ruta) => {
    const res = await request(app)[metodo](ruta);
    expect(res.status).toBe(401);
    expect(res.body.mensaje).toContain('Inicia sesión');
  });

  it('un token falso responde 401', async () => {
    const res = await request(app).get('/api/productos').set('Authorization', 'Bearer abc');
    expect(res.status).toBe(401);
  });

  it('sin correo verificado responde 403', async () => {
    const res = await request(app)
      .get('/api/productos')
      .set('Authorization', `Bearer ${token({ datos: { email_verified: false } })}`);
    expect(res.status).toBe(403);
  });

  it('crear el perfil no exige todavía el correo verificado', async () => {
    const res = await request(app)
      .post('/api/usuarios/perfil')
      .set('Authorization', `Bearer ${token({ datos: { email_verified: false } })}`)
      .send({ nombre: '' });
    // Pasa la sesión y falla por los datos.
    expect(res.status).toBe(400);
  });

  it('datos incompletos en el perfil responden 400', async () => {
    const res = await request(app)
      .post('/api/usuarios/perfil')
      .set('Authorization', `Bearer ${token()}`)
      .send({ nombre: '' });
    expect(res.status).toBe(400);
  });

  it('un fallo interno responde 500 sin dar detalles', async () => {
    const res = await request(app)
      .get('/api/productos')
      .set('Authorization', `Bearer ${token()}`);
    expect(res.status).toBe(500);
    expect(JSON.stringify(res.body)).not.toContain('consultar');
  });
});
