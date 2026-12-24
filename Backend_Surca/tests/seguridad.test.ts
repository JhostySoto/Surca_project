import { randomBytes } from 'node:crypto';
import { readFileSync } from 'node:fs';
import pg from 'pg';
import request from 'supertest';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { crearApp } from '../src/app.js';

// Ataques típicos contra la API. Necesita un PostgreSQL desechable (ver pedidos.test.ts).
// Nunca apuntar a Supabase. Todos los datos son inventados.
const url = process.env.SURCA_TEST_DB_URL;
const leer = (ruta: string) => readFileSync(new URL(ruta, import.meta.url), 'utf8');

describe.skipIf(!url)('ataques contra la API', () => {
  const base = `surca_prueba_seg_${randomBytes(4).toString('hex')}`;
  let admin: pg.Client;
  let pool: pg.Pool;
  let app: ReturnType<typeof crearApp>;

  beforeAll(async () => {
    admin = new pg.Client({ connectionString: url! });
    await admin.connect();
    await admin.query(`CREATE DATABASE ${base}`);
    const destino = new URL(url!);
    destino.pathname = `/${base}`;
    pool = new pg.Pool({ connectionString: destino.toString() });
    for (const archivo of ['schema', '002_local_y_presentacion', '003_administrador', '004_mas_categorias', '005_sesiones', '006_repartidor', '007_fotos']) {
      await pool.query(leer(`../db/${archivo}.sql`));
    }
    app = crearApp({
      pool,
      limitePorMinuto: 1000,
      verificar: async (token) => ({
        uid: token,
        correo: `${token}@prueba.ec`,
        correoVerificado: true,
      }),
    });
  });

  afterAll(async () => {
    await pool?.end();
    await admin?.query(`DROP DATABASE IF EXISTS ${base} WITH (FORCE)`);
    await admin?.end();
  });

  const como = (quien: string) => ({
    get: (ruta: string) => request(app).get(ruta).auth(quien, { type: 'bearer' }),
    post: (ruta: string) => request(app).post(ruta).auth(quien, { type: 'bearer' }),
    patch: (ruta: string) => request(app).patch(ruta).auth(quien, { type: 'bearer' }),
    put: (ruta: string) => request(app).put(ruta).auth(quien, { type: 'bearer' }),
  });

  const producto = {
    nombre: 'Papa de prueba',
    categoria: 'tuberculos',
    precio_centavos: 100,
    unidad: 'libra',
    cantidad: 50,
    clave_idempotencia: 'clave-seguridad-1',
  };

  let productoId = '';

  beforeAll(async () => {
    await como('vende').post('/api/usuarios/perfil').send({ nombre: 'Local de prueba', rol: 'productor' });
    await como('compra').post('/api/usuarios/perfil').send({ nombre: 'Compradora', rol: 'comprador' });
    await como('otra').post('/api/usuarios/perfil').send({ nombre: 'Otra persona', rol: 'comprador' });
    await como('rival').post('/api/usuarios/perfil').send({ nombre: 'Local rival', rol: 'productor' });
    productoId = (await como('vende').post('/api/productos').send(producto)).body.id;
  });

  describe('registro y rol', () => {
    it('un campo de más en el registro no sube el rol: la cuenta nace sin privilegios', async () => {
      const respuesta = await como('astuto')
        .post('/api/usuarios/perfil')
        .send({ nombre: 'Astuto', rol: 'comprador', admin: true, activo: true, id: 'x', firebase_uid: 'otro' });
      expect(respuesta.status).toBe(201);
      expect(respuesta.body.rol).toBe('comprador');
      expect((await como('astuto').get('/api/admin/resumen')).status).toBe(403);
    });

    it('no se puede cambiar el rol ni el correo editando el perfil', async () => {
      for (const campo of [{ rol: 'admin' }, { correo: 'jefe@prueba.ec' }, { activo: true }, { id: 'x' }]) {
        expect((await como('compra').patch('/api/usuarios/yo').send(campo)).status).toBe(400);
      }
      expect((await como('compra').get('/api/usuarios/yo')).body.rol).toBe('comprador');
    });

    it('registrarse como productor o admin en minúsculas, mayúsculas o con arreglos tampoco sirve', async () => {
      for (const rol of ['ADMIN', 'Admin', ['admin'], { rol: 'admin' }, null, 1]) {
        const respuesta = await como('truco').post('/api/usuarios/perfil').send({ nombre: 'Truco', rol });
        expect(respuesta.status).toBe(400);
      }
    });
  });

  describe('rutas de administración', () => {
    const rutas = ['/api/admin/resumen', '/api/admin/usuarios', '/api/admin/productos', '/api/admin/pedidos', '/api/admin/acciones'];

    it('sin sesión responden 401', async () => {
      for (const ruta of rutas) expect((await request(app).get(ruta)).status).toBe(401);
    });

    it('con una sesión que no es de administrador responden 403, sea cual sea el rol', async () => {
      for (const quien of ['compra', 'vende']) {
        for (const ruta of rutas) expect((await como(quien).get(ruta)).status).toBe(403);
      }
      const ocultar = await como('compra').patch(`/api/admin/productos/${productoId}`).send({ bloqueado: true, motivo: 'abuso' });
      expect(ocultar.status).toBe(403);
    });

    it('un encabezado que dice ser admin no cambia nada: el rol sale de la base', async () => {
      const respuesta = await request(app)
        .get('/api/admin/resumen')
        .auth('compra', { type: 'bearer' })
        .set('X-Rol', 'admin')
        .set('X-Forwarded-User', 'admin');
      expect(respuesta.status).toBe(403);
    });
  });

  describe('identificadores ajenos en la URL (IDOR)', () => {
    it('un productor no edita ni toca la disponibilidad del producto de otro', async () => {
      const ruta = `/api/productos/${productoId}`;
      expect((await como('rival').patch(ruta).send({ precio_centavos: 1 })).status).toBe(404);
      const cantidad = await como('rival').post(`${ruta}/disponibilidad`).send({ disponible_visto: 50, disponible_nuevo: 0 });
      expect(cantidad.status).toBe(404);
      const [propio] = (await como('vende').get('/api/mis-productos')).body;
      expect(propio).toMatchObject({ precio_centavos: 100, cantidad_disponible: 50 });
    });

    it('un comprador no ve los pedidos de otro ni los recibidos de un productor', async () => {
      await como('compra')
        .post('/api/pedidos')
        .send({ producto_id: productoId, cantidad: 2, precio_unitario_centavos: 100, clave_idempotencia: 'pedido-seg-1' });
      expect((await como('otra').get('/api/pedidos')).body).toEqual([]);
      expect((await como('compra').get('/api/pedidos/recibidos')).status).toBe(403);
      expect((await como('rival').get('/api/pedidos/recibidos')).body).toEqual([]);
    });

    it('el productor rival no cambia el estado de un pedido que no es suyo', async () => {
      const [{ id }] = (await como('compra').get('/api/pedidos')).body;
      for (const estado of ['confirmado', 'rechazado', 'entregado']) {
        expect((await como('rival').patch(`/api/pedidos/${id}/estado`).send({ estado })).status).toBe(404);
      }
      expect((await como('compra').patch(`/api/pedidos/${id}/estado`).send({ estado: 'entregado' })).status).toBe(403);
    });

    it('los identificadores raros se responden como "no existe", sin error interno', async () => {
      const raros = ['../../etc/passwd', "1'%20OR%20'1'='1", '%00', '00000000-0000-0000-0000-000000000000', 'null', '-1'];
      for (const id of raros) {
        const editar = await como('vende').patch(`/api/productos/${id}`).send({ precio_centavos: 5 });
        const estado = await como('vende').patch(`/api/pedidos/${id}/estado`).send({ estado: 'confirmado' });
        expect([400, 404]).toContain(editar.status);
        expect([400, 404]).toContain(estado.status);
      }
    });
  });

  describe('precio, cantidad y totales', () => {
    const pedido = (extra: Record<string, unknown>) => ({
      producto_id: productoId,
      cantidad: 1,
      precio_unitario_centavos: 100,
      clave_idempotencia: `pedido-${randomBytes(6).toString('hex')}`,
      ...extra,
    });

    it('un precio inventado por la app se rechaza y no se guarda', async () => {
      const respuesta = await como('compra').post('/api/pedidos').send(pedido({ precio_unitario_centavos: 1 }));
      expect(respuesta.status).toBe(409);
      expect(respuesta.body.precio_centavos).toBe(100);
    });

    it('el total lo calcula el servidor: un total_centavos enviado se ignora', async () => {
      const respuesta = await como('compra').post('/api/pedidos').send(pedido({ cantidad: 3, total_centavos: 1 }));
      expect(respuesta.status).toBe(201);
      expect(respuesta.body.total_centavos).toBe(300);
    });

    it('cantidades negativas, cero, decimales, textos o gigantes se rechazan', async () => {
      for (const cantidad of [-5, 0, 1.5, '2', null, 1e12, Number.MAX_SAFE_INTEGER]) {
        const respuesta = await como('compra').post('/api/pedidos').send(pedido({ cantidad }));
        expect([400, 409]).toContain(respuesta.status);
      }
    });

    it('un precio negativo o cero al publicar se rechaza', async () => {
      for (const precio_centavos of [-1, 0, 0.5, '10', 1e12]) {
        const respuesta = await como('vende')
          .post('/api/productos')
          .send({ ...producto, precio_centavos, clave_idempotencia: `p-${randomBytes(6).toString('hex')}` });
        expect(respuesta.status).toBe(400);
      }
    });

    it('un comprador no edita el precio de un producto', async () => {
      expect((await como('compra').patch(`/api/productos/${productoId}`).send({ precio_centavos: 1 })).status).toBe(403);
    });

    it('el inventario nunca queda en negativo aunque se pida más de lo que hay', async () => {
      const respuesta = await como('compra').post('/api/pedidos').send(pedido({ cantidad: 9999 }));
      expect(respuesta.status).toBe(409);
      const [propio] = (await como('vende').get('/api/mis-productos')).body;
      expect(propio.cantidad_disponible).toBeGreaterThanOrEqual(0);
    });
  });

  describe('inyección SQL', () => {
    const cargas = [
      "'; DROP TABLE usuarios; --",
      "' OR '1'='1",
      "Robert'); DELETE FROM pedidos; --",
      '" OR ""="',
      '1; SELECT pg_sleep(5)',
      "\\'; UPDATE usuarios SET rol='admin' WHERE '1'='1",
    ];

    it('los textos con SQL se guardan como texto y no ejecutan nada', async () => {
      for (const [i, carga] of cargas.entries()) {
        const respuesta = await como('vende')
          .post('/api/productos')
          .send({ ...producto, nombre: carga.slice(0, 120), descripcion: carga, clave_idempotencia: `sql-${i}-${randomBytes(4).toString('hex')}` });
        expect(respuesta.status).toBe(201);
        expect(respuesta.body.nombre).toBe(carga.slice(0, 120));
      }
      expect((await pool.query('SELECT count(*)::int AS n FROM usuarios')).rows[0].n).toBeGreaterThanOrEqual(5);
      expect((await pool.query("SELECT count(*)::int AS n FROM usuarios WHERE rol = 'admin'")).rows[0].n).toBe(0);
      expect((await pool.query('SELECT count(*)::int AS n FROM pedidos')).rows[0].n).toBeGreaterThan(0);
    });

    it('un campo con nombre de columna falso no se acepta como columna', async () => {
      const respuesta = await como('vende')
        .patch(`/api/productos/${productoId}`)
        .send({ 'nombre = nombre, precio_centavos': 1, "activo = true WHERE 1=1; --": true });
      expect(respuesta.status).toBe(400);
      const [propio] = (await como('vende').get('/api/mis-productos')).body.filter((p: { id: string }) => p.id === productoId);
      expect(propio.precio_centavos).toBe(100);
    });

    it('el teléfono y los números solo aceptan lo que deben', async () => {
      const respuesta = await como('vende')
        .put('/api/productores/yo')
        .send({ nombre_local: 'Local SQL', tipo: 'Finca', origen: 'Loja', telefono: "0999'; DROP TABLE locales;--" });
      expect(respuesta.status).toBe(400);
    });
  });

  describe('scripts y datos maliciosos en el perfil', () => {
    const scripts = ['<script>alert(1)</script>', '<img src=x onerror=alert(1)>', '"><svg onload=alert(1)>', 'javascript:alert(1)'];

    it('se devuelven como texto plano en JSON, sin cambiar y con el tipo de contenido correcto', async () => {
      for (const carga of scripts) {
        const respuesta = await como('compra').patch('/api/usuarios/yo').send({ nombre: carga, sector: carga.slice(0, 60) });
        expect(respuesta.status).toBe(200);
        expect(respuesta.headers['content-type']).toMatch(/application\/json/);
        expect(respuesta.headers['x-content-type-options']).toBe('nosniff');
        expect(respuesta.body.nombre).toBe(carga);
      }
    });
  });

  describe('cuerpos y encabezados abusivos', () => {
    it('un JSON roto responde 400 sin mostrar detalles internos', async () => {
      const respuesta = await request(app)
        .post('/api/usuarios/perfil')
        .auth('roto', { type: 'bearer' })
        .set('Content-Type', 'application/json')
        .send('{"nombre": "x", ');
      expect(respuesta.status).toBe(400);
      expect(JSON.stringify(respuesta.body)).not.toMatch(/SyntaxError|at |node_modules|stack/i);
    });

    it('un cuerpo enorme se corta con 413', async () => {
      const respuesta = await como('compra').patch('/api/usuarios/yo').send({ nombre: 'a'.repeat(2_000_000) });
      expect(respuesta.status).toBe(413);
    });

    it('un nombre de 120 caracteres pasa y uno de 121 no', async () => {
      expect((await como('compra').patch('/api/usuarios/yo').send({ nombre: 'a'.repeat(120) })).status).toBe(200);
      expect((await como('compra').patch('/api/usuarios/yo').send({ nombre: 'a'.repeat(121) })).status).toBe(400);
    });

    it('las respuestas llevan los encabezados de helmet y no dicen que usan Express', async () => {
      const respuesta = await request(app).get('/api/salud');
      expect(respuesta.headers['x-powered-by']).toBeUndefined();
      expect(respuesta.headers['strict-transport-security']).toBeDefined();
      expect(respuesta.headers['x-content-type-options']).toBe('nosniff');
    });
  });

  describe('fuerza bruta y sesiones', () => {
    it('quien insiste con tokens que no sirven queda frenado con 429', async () => {
      const intento = crearApp({
        pool,
        fallosDeSesion: 5,
        verificar: async () => {
          throw new Error('token malo');
        },
      });
      const estados: number[] = [];
      for (let i = 0; i < 8; i++) {
        estados.push((await request(intento).get('/api/usuarios/yo').auth(`adivino-${i}`, { type: 'bearer' })).status);
      }
      expect(estados.slice(0, 5)).toEqual([401, 401, 401, 401, 401]);
      expect(estados.at(-1)).toBe(429);
    });

    it('con una lista de páginas autorizadas, otra página no recibe permiso de CORS', async () => {
      const cerrada = crearApp({ pool, origenes: ['https://surca.example'] });
      const ajena = await request(cerrada).get('/api/salud').set('Origin', 'https://malo.example');
      const propia = await request(cerrada).get('/api/salud').set('Origin', 'https://surca.example');
      expect(ajena.headers['access-control-allow-origin']).toBeUndefined();
      expect(propia.headers['access-control-allow-origin']).toBe('https://surca.example');
    });

    it('el encabezado de autorización mal formado se rechaza', async () => {
      for (const valor of ['', 'Bearer', 'Basic abc', 'bearer', 'Bearer  ']) {
        const respuesta = await request(app).get('/api/usuarios/yo').set('Authorization', valor);
        expect(respuesta.status).toBe(401);
      }
    });
  });
});
