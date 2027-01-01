import { randomBytes } from 'node:crypto';
import { readFileSync } from 'node:fs';
import pg from 'pg';
import request from 'supertest';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { crearApp } from '../src/app.js';
import { darAdministrador } from '../src/db/admin.js';

// Necesita un PostgreSQL desechable (ver pedidos.test.ts). Nunca apuntar a Supabase.
// Los usuarios y productos de estas pruebas son inventados.
const url = process.env.SURCA_TEST_DB_URL;
const leer = (ruta: string) => readFileSync(new URL(ruta, import.meta.url), 'utf8');

describe.skipIf(!url)('rutas de usuarios, productos y pedidos', () => {
  const base = `surca_prueba_api_${randomBytes(4).toString('hex')}`;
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
    await pool.query(leer('../db/schema.sql'));
    await pool.query(leer('../db/002_local_y_presentacion.sql'));
    await pool.query(leer('../db/003_administrador.sql'));
    await pool.query(leer('../db/004_mas_categorias.sql'));
    await pool.query(leer('../db/005_sesiones.sql'));
    await pool.query(leer('../db/006_repartidor.sql'));
    await pool.query(leer('../db/007_fotos.sql'));
    await pool.query(leer('../db/008_repartidor_disponible.sql'));
    await pool.query(leer('../db/009_revision_fotos.sql'));
    await pool.query(leer('../db/010_calificaciones.sql'));
    await pool.query(leer('../db/011_traducciones.sql'));
    await pool.query(leer('../db/012_ia_nombres.sql'));
    await pool.query(leer('../db/013_cedula_repartidor.sql'));
    await pool.query(leer('../db/014_revision_repartidor.sql'));
    await pool.query(leer('../db/015_entregas.sql'));
    await pool.query(leer('../db/016_segunda_foto.sql'));
    await pool.query(leer('../db/017_superadministrador.sql'));
    // En las pruebas el "token" es directamente el nombre de la persona.
    app = crearApp({
      pool,
      limitePorMinuto: 1000,
      verificar: async (token) => ({
        uid: token,
        correo: `${token.replace('-bis', '')}@prueba.ec`,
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

  const nuevo = {
    nombre: 'Haba de prueba',
    categoria: 'otros',
    precio_centavos: 60,
    unidad: 'libra',
    cantidad: 20,
    clave_idempotencia: 'clave-prueba-1',
  };

  it('crea el perfil una sola vez y no deja repetir el correo', async () => {
    expect((await como('pia').get('/api/usuarios/yo')).status).toBe(404);
    const perfil = { nombre: 'Finca Prueba', rol: 'productor' };
    expect((await como('pia').post('/api/usuarios/perfil').send(perfil)).status).toBe(201);
    const repetido = await como('pia')
      .post('/api/usuarios/perfil')
      .send({ ...perfil, rol: 'comprador' });
    expect(repetido.status).toBe(200);
    expect(repetido.body).toEqual({ ...perfil, correo: 'pia@prueba.ec', telefono: '', sector: '' });
    expect((await como('pia-bis').post('/api/usuarios/perfil').send(perfil)).status).toBe(409);
  });

  it('el repartidor guarda sus datos y nadie más entra a esa ruta', async () => {
    await como('rita').post('/api/usuarios/perfil').send({ nombre: 'Rita Prueba', rol: 'repartidor' });
    const datos = { telefono: '0999999999', sector: 'Sucre', vehiculo: 'Moto', cilindraje: '125', placa: 'ab123c' };
    const alta = await como('rita')
      .put('/api/repartidores/yo')
      .send({ ...datos, licencia: true, turnos: ['tarde'] });
    expect(alta.status).toBe(200);
    // Editar sin licencia ni turnos conserva lo del registro.
    await como('rita').put('/api/repartidores/yo').send({ ...datos, sector: 'El Valle' });
    expect((await como('rita').get('/api/repartidores/yo')).body).toMatchObject({
      ...datos,
      sector: 'El Valle',
      placa: 'AB123C',
      licencia: true,
      turnos: ['tarde'],
      disponible: true,
      revision: 'pendiente',
    });
    await como('rita').put('/api/repartidores/yo/disponible').send({ disponible: false });
    expect((await como('rita').get('/api/repartidores/yo')).body.disponible).toBe(false);
    expect((await como('rita').put('/api/repartidores/yo').send({ ...datos, rol: 'admin' })).status).toBe(400);
    await como('ana').post('/api/usuarios/perfil').send({ nombre: 'Ana', rol: 'comprador' });
    expect((await como('ana').get('/api/repartidores/yo')).status).toBe(403);
    expect((await request(app).get('/api/repartidores/yo')).status).toBe(401);
    expect((await como('rita').post('/api/productos').send(nuevo)).status).toBe(403);
  });

  it('las fotos se guardan, se reemplazan y solo se aceptan imágenes', async () => {
    await como('rita').post('/api/usuarios/perfil').send({ nombre: 'Rita Prueba', rol: 'repartidor' });
    // Bytes inventados con la cabecera de un JPG.
    const jpg = Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0]), Buffer.alloc(20, 1)]);
    const subir = (datos: Buffer) =>
      como('rita').put('/api/usuarios/yo/foto').set('content-type', 'application/octet-stream').send(datos);
    expect((await como('rita').get('/api/usuarios/yo/foto')).status).toBe(404);
    expect((await subir(Buffer.from('<?php echo 1; ?> no es una foto'))).status).toBe(400);
    expect((await subir(jpg)).status).toBe(204);
    expect((await subir(jpg)).status).toBe(204);
    expect((await pool.query('SELECT count(*)::int AS n FROM fotos')).rows[0].n).toBe(1);
    const leida = await como('rita').get('/api/usuarios/yo/foto');
    expect(leida.headers['content-type']).toBe('image/jpeg');
    expect(leida.body).toEqual(jpg);
    // La foto de perfil no sale por la ruta pública.
    const { foto_id } = (await pool.query("SELECT foto_id FROM usuarios WHERE firebase_uid = 'rita'")).rows[0];
    expect((await request(app).get(`/api/fotos/${foto_id}`)).status).toBe(404);
  });

  it('publica una sola vez y el comprador no puede publicar', async () => {
    await como('ana').post('/api/usuarios/perfil').send({ nombre: 'Ana', rol: 'comprador' });
    expect((await como('ana').post('/api/productos').send(nuevo)).status).toBe(403);

    const primero = await como('pia').post('/api/productos').send(nuevo);
    const segundo = await como('pia').post('/api/productos').send(nuevo);
    expect(primero.status).toBe(201);
    expect(segundo.status).toBe(200);
    expect(segundo.body.id).toBe(primero.body.id);

    const catalogo = await como('ana').get('/api/productos');
    expect(catalogo.body).toHaveLength(1);
    expect(catalogo.body[0]).toMatchObject({
      nombre: 'Haba de prueba',
      productor: 'Finca Prueba',
      cantidad_disponible: 20,
    });
  });

  it('solo el dueño edita, y solo los campos permitidos', async () => {
    await como('leo').post('/api/usuarios/perfil').send({ nombre: 'Otro local', rol: 'productor' });
    const [{ id }] = (await como('pia').get('/api/mis-productos')).body;

    const cambio = { nombre: 'Haba tierna', precio_centavos: 75 };
    expect((await como('leo').patch(`/api/productos/${id}`).send(cambio)).status).toBe(404);
    expect((await como('pia').patch('/api/productos/abc').send(cambio)).status).toBe(404);
    expect((await como('pia').patch(`/api/productos/${id}`).send({ cantidad_disponible: 9 })).status).toBe(400);
    expect((await como('pia').patch(`/api/productos/${id}`).send({})).status).toBe(400);

    const editado = await como('pia').patch(`/api/productos/${id}`).send(cambio);
    expect(editado.body).toMatchObject(cambio);
  });

  it('la disponibilidad no pisa un cambio que la persona no vio', async () => {
    const [{ id }] = (await como('pia').get('/api/mis-productos')).body;
    const ruta = `/api/productos/${id}/disponibilidad`;
    const envio = { disponible_visto: 20, disponible_nuevo: 15 };

    expect((await como('pia').post(ruta).send(envio)).body.cantidad_disponible).toBe(15);
    // El mismo envío repetido no resta otra vez.
    expect((await como('pia').post(ruta).send(envio)).status).toBe(200);

    const viejo = await como('pia').post(ruta).send({ disponible_visto: 20, disponible_nuevo: 30 });
    expect(viejo.status).toBe(409);
    expect(viejo.body.disponible).toBe(15);
  });

  it('un pedido enviado dos veces se guarda una sola vez', async () => {
    const [{ id }] = (await como('pia').get('/api/mis-productos')).body;
    const pedido = {
      producto_id: id,
      cantidad: 5,
      precio_unitario_centavos: 75,
      clave_idempotencia: 'pedido-prueba-1',
    };
    expect((await como('pia').post('/api/pedidos').send(pedido)).status).toBe(403);

    const primero = await como('ana').post('/api/pedidos').send(pedido);
    const segundo = await como('ana').post('/api/pedidos').send(pedido);
    expect(primero.status).toBe(201);
    expect(segundo.status).toBe(200);
    expect(segundo.body.id).toBe(primero.body.id);
    expect(primero.body).toMatchObject({ total_centavos: 375, estado: 'enviado', imagen: '' });
    const mios = (await como('ana').get('/api/pedidos')).body;
    expect(mios).toHaveLength(1);
    // El comprador ve a quién le compró.
    expect(mios[0].productor).toEqual(expect.any(String));
    expect(primero.body.productor).toBe(mios[0].productor);
    expect((await como('ana').get('/api/productos')).body[0].cantidad_disponible).toBe(10);

    const caro = { ...pedido, precio_unitario_centavos: 60, clave_idempotencia: 'pedido-prueba-2' };
    const cambiado = await como('ana').post('/api/pedidos').send(caro);
    expect(cambiado.status).toBe(409);
    expect(cambiado.body.precio_centavos).toBe(75);
  });

  it('solo el productor dueño ve y cambia el pedido recibido', async () => {
    const recibidos = (await como('pia').get('/api/pedidos/recibidos')).body;
    expect(recibidos).toHaveLength(1);
    expect(recibidos[0].comprador).toBe('Ana');
    expect(recibidos[0]).not.toHaveProperty('correo');
    expect((await como('leo').get('/api/pedidos/recibidos')).body).toEqual([]);

    const ruta = `/api/pedidos/${recibidos[0].id}/estado`;
    expect((await como('leo').patch(ruta).send({ estado: 'confirmado' })).status).toBe(404);
    expect((await como('ana').patch(ruta).send({ estado: 'confirmado' })).status).toBe(403);
    expect((await como('pia').patch(ruta).send({ estado: 'enviado' })).status).toBe(400);
    expect((await como('pia').patch(ruta).send({ estado: 'entregado' })).status).toBe(409);
    expect((await como('pia').patch(ruta).send({ estado: 'confirmado' })).body.estado).toBe('confirmado');
  });

  it('un producto desactivado sale del catálogo', async () => {
    const [{ id }] = (await como('pia').get('/api/mis-productos')).body;
    await como('pia').patch(`/api/productos/${id}`).send({ activo: false });
    expect((await como('ana').get('/api/productos')).body).toEqual([]);
    // Es un borrado lógico: ya no se muestra, pero sigue en la base de datos.
    const guardado = await pool.query('SELECT activo FROM productos WHERE id = $1', [id]);
    expect(guardado.rows).toEqual([{ activo: false }]);
  });

  it('guarda los datos de contacto sin dejar cambiar el rol', async () => {
    const cambio = await como('ana').patch('/api/usuarios/yo').send({ telefono: '099 000 0000', sector: 'Malacatos' });
    expect(cambio.body).toMatchObject({ nombre: 'Ana', telefono: '099 000 0000', sector: 'Malacatos' });
    expect((await como('ana').patch('/api/usuarios/yo').send({ rol: 'productor' })).status).toBe(400);
  });

  it('el local da nombre a los productos y no se puede repetir', async () => {
    const ruta = '/api/productores/yo';
    const local = { nombre_local: 'Granja simulada', tipo: 'Granja', origen: 'Vilcabamba' };
    expect((await request(app).put(ruta).auth('leo', { type: 'bearer' }).send(local)).status).toBe(200);
    const repetido = await request(app)
      .put(ruta)
      .auth('pia', { type: 'bearer' })
      .send({ ...local, nombre_local: 'GRANJA SIMULADA' });
    expect(repetido.status).toBe(409);
    expect((await request(app).put(ruta).auth('ana', { type: 'bearer' }).send(local)).status).toBe(403);
    expect((await como('pia').get(ruta)).status).toBe(404);
    expect((await como('ana').get('/api/productores')).body).toHaveLength(1);

    const producto = await como('leo').post('/api/productos').send({ ...nuevo, clave_idempotencia: 'clave-leo-1' });
    expect(producto.body).toMatchObject({ productor: 'Granja simulada', otra_presentacion: null });
  });

  it('la segunda presentación tiene su precio, su cantidad y sus pedidos', async () => {
    const datos = {
      ...nuevo,
      nombre: 'Mango de prueba',
      otra_presentacion: { unidad: 'unidad', precio_centavos: 20, cantidad: 50 },
      clave_idempotencia: 'clave-leo-2',
    };
    const alta = await como('leo').post('/api/productos').send(datos);
    expect(alta.status).toBe(201);
    expect((await como('leo').post('/api/productos').send(datos)).status).toBe(200);
    const otra = alta.body.otra_presentacion;
    expect(otra).toMatchObject({ unidad: 'unidad', precio_centavos: 20, cantidad_disponible: 50 });
    // La presentación no sale como un producto aparte.
    expect((await como('leo').get('/api/mis-productos')).body).toHaveLength(2);

    expect((await como('leo').patch(`/api/productos/${otra.id}`).send({ nombre: 'Otro' })).status).toBe(400);
    const precio = await como('leo').patch(`/api/productos/${otra.id}`).send({ precio_centavos: 25 });
    expect(precio.body.id).toBe(alta.body.id);
    expect(precio.body.otra_presentacion.precio_centavos).toBe(25);

    await como('leo').patch(`/api/productos/${alta.body.id}`).send({ nombre: 'Mango maduro' });
    const pedido = await como('ana').post('/api/pedidos').send({
      producto_id: otra.id,
      cantidad: 4,
      precio_unitario_centavos: 25,
      clave_idempotencia: 'pedido-prueba-3',
    });
    expect(pedido.body).toMatchObject({ producto: 'Mango maduro', unidad: 'unidad', total_centavos: 100 });
    const despues = (await como('leo').get('/api/mis-productos')).body.find(
      (p: { id: string }) => p.id === alta.body.id,
    );
    expect(despues.cantidad_disponible).toBe(20);
    expect(despues.otra_presentacion.cantidad_disponible).toBe(46);

    // Al retirar el producto, la otra presentación tampoco se puede pedir.
    await como('leo').patch(`/api/productos/${alta.body.id}`).send({ activo: false });
    const tarde = await como('ana').post('/api/pedidos').send({
      producto_id: otra.id,
      cantidad: 1,
      precio_unitario_centavos: 25,
      clave_idempotencia: 'pedido-prueba-4',
    });
    expect(tarde.status).toBe(404);
  });

  it('solo una cuenta aparte se vuelve administradora, y nadie se registra como tal', async () => {
    const registro = await como('jefa').post('/api/usuarios/perfil').send({ nombre: 'Jefa', rol: 'admin' });
    expect(registro.status).toBe(400);
    await como('jefa').post('/api/usuarios/perfil').send({ nombre: 'Jefa', rol: 'comprador' });
    expect((await como('jefa').get('/api/admin/resumen')).status).toBe(403);

    const cliente = await pool.connect();
    try {
      await expect(darAdministrador(cliente as unknown as pg.Client, 'ana@prueba.ec')).rejects.toThrow('aparte');
      await expect(darAdministrador(cliente as unknown as pg.Client, 'nadie@prueba.ec')).rejects.toThrow('No hay');
      await darAdministrador(cliente as unknown as pg.Client, 'JEFA@prueba.ec');
    } finally {
      cliente.release();
    }
    expect((await como('jefa').get('/api/admin/resumen')).status).toBe(200);
    expect((await como('ana').get('/api/admin/usuarios')).status).toBe(403);
    expect((await como('ana').get('/api/admin/ia')).status).toBe(403);
    expect((await como('jefa').get('/api/admin/ia')).status).toBe(200);
    expect((await como('pia').get('/api/admin/pedidos')).status).toBe(403);
  });

  it('el administrador ve lo necesario, sin teléfono ni sector', async () => {
    const resumen = (await como('jefa').get('/api/admin/resumen')).body;
    expect(resumen).toMatchObject({ productores: 2, compradores: 1 });
    expect(resumen.pedidos.confirmado).toBeGreaterThan(0);
    const usuarios = (await como('jefa').get('/api/admin/usuarios')).body;
    expect(usuarios).toHaveLength(5); // incluye al repartidor
    for (const u of usuarios) {
      expect(u).not.toHaveProperty('telefono');
      expect(u).not.toHaveProperty('sector');
    }
    expect((await como('jefa').get('/api/admin/pedidos')).body[0]).toHaveProperty('comprador');
  });

  it('ocultar un producto lo saca del catálogo y el productor no puede deshacerlo', async () => {
    const alta = await como('leo').post('/api/productos').send({ ...nuevo, clave_idempotencia: 'clave-leo-3' });
    const ruta = `/api/admin/productos/${alta.body.id}`;
    expect((await como('jefa').patch(ruta).send({ bloqueado: true })).status).toBe(400);
    expect((await como('jefa').patch(ruta).send({ bloqueado: true, motivo: 'Prueba' })).status).toBe(200);
    await como('jefa').patch(ruta).send({ bloqueado: true, motivo: 'Prueba' });
    await como('leo').patch(`/api/productos/${alta.body.id}`).send({ activo: true });
    const catalogo = (await como('ana').get('/api/productos')).body;
    expect(catalogo.map((p: { id: string }) => p.id)).not.toContain(alta.body.id);
    const pedido = await como('ana').post('/api/pedidos').send({
      producto_id: alta.body.id,
      cantidad: 1,
      precio_unitario_centavos: 60,
      clave_idempotencia: 'pedido-prueba-9',
    });
    expect(pedido.status).toBe(404);
    const acciones = (await como('jefa').get('/api/admin/acciones')).body;
    expect(acciones).toHaveLength(1);
    expect(acciones[0]).toMatchObject({ accion: 'ocultar_producto', motivo: 'Prueba', admin: 'Jefa' });
  });

  it('una cuenta desactivada no puede usar la app', async () => {
    const usuarios = (await como('jefa').get('/api/admin/usuarios')).body;
    const de = (nombre: string) => usuarios.find((u: { nombre: string }) => u.nombre === nombre).id;
    const desactivar = { activo: false, motivo: 'Prueba' };
    expect((await como('jefa').patch(`/api/admin/usuarios/${de('Jefa')}`).send(desactivar)).status).toBe(403);
    expect((await como('jefa').patch(`/api/admin/usuarios/${de('Ana')}`).send(desactivar)).status).toBe(200);
    expect((await como('ana').get('/api/productos')).status).toBe(403);
    await como('jefa').patch(`/api/admin/usuarios/${de('Ana')}`).send({ activo: true });
    expect((await como('ana').get('/api/productos')).status).toBe(200);
  });

  // El detector es de mentira: marca las fotos según su último byte. No hay imágenes sensibles.
  it('una foto sospechosa oculta el producto hasta que el administrador decide', async () => {
    const conDetector = crearApp({
      pool,
      limitePorMinuto: 1000,
      verificar: async (token) => ({ uid: token, correo: `${token}@prueba.ec`, correoVerificado: true }),
      revisarFoto: async (datos) => {
        if (datos.at(-1) === 2) throw new Error('sin servicio (simulado)');
        return datos.at(-1) === 1 ? { motivo: 'violencia', puntaje: 61.6 } : null;
      },
    });
    const foto = (marca: number) => Buffer.from([0xff, 0xd8, 0xff, 0, 0, 0, 0, 0, 0, 0, 0, marca]);
    const alta = await como('pia')
      .post('/api/productos')
      .send({ ...nuevo, nombre: 'Foto revisada', clave_idempotencia: 'clave-revision-1' });
    const subir = (marca: number) =>
      request(conDetector)
        .put(`/api/productos/${alta.body.id}/foto`)
        .auth('pia', { type: 'bearer' })
        .set('Content-Type', 'image/jpeg')
        .send(foto(marca));
    const enCatalogo = async () =>
      (await como('pia').get('/api/productos')).body.some((p: { id: string }) => p.id === alta.body.id);
    const alertas = async () => (await como('jefa').get('/api/admin/alertas')).body;
    const decidir = (id: string, decision: string) =>
      como('jefa').patch(`/api/admin/alertas/${id}`).send({ decision });

    expect((await subir(0)).status).toBe(200);
    expect(await enCatalogo()).toBe(true);
    await subir(1);
    expect(await enCatalogo()).toBe(false);
    let [alerta] = await alertas();
    expect(alerta).toMatchObject({ producto: 'Foto revisada', motivo: 'violencia', puntaje: 62 });
    expect((await como('pia').patch(`/api/admin/alertas/${alerta.id}`).send({ decision: 'aprobar' })).status).toBe(403);
    expect((await decidir(alerta.id, 'aprobar')).status).toBe(200);
    expect((await decidir(alerta.id, 'rechazar')).status).toBe(200);
    expect(await enCatalogo()).toBe(true);
    expect(await alertas()).toEqual([]);

    // Si el detector falla, no se publica sola. Una foto limpia la reemplaza.
    await subir(2);
    expect((await alertas())[0].motivo).toBe('sin_revisar');
    await subir(0);
    expect(await alertas()).toEqual([]);
    expect(await enCatalogo()).toBe(true);

    await subir(1);
    [alerta] = await alertas();
    await decidir(alerta.id, 'rechazar');
    expect((await request(app).get(`/api${alerta.imagen}`)).status).toBe(404);
    expect(await enCatalogo()).toBe(true);

    await subir(1);
    [alerta] = await alertas();
    await decidir(alerta.id, 'bloquear');
    const cuenta = await pool.query('SELECT activo FROM usuarios WHERE id = $1', [alerta.productor_id]);
    expect(cuenta.rows[0].activo).toBe(false);
    await pool.query('UPDATE usuarios SET activo = TRUE WHERE id = $1', [alerta.productor_id]);
  });


  it('se califica al productor solo con un pedido propio entregado', async () => {
    const { id, productor } = (await como('ana').get('/api/pedidos')).body.find((p: { estado: string }) => p.estado === 'confirmado');
    const ruta = `/api/pedidos/${id}/calificacion`;
    expect((await como('ana').put(ruta).send({ estrellas: 5 })).status).toBe(409);
    await como('pia').patch(`/api/pedidos/${id}/estado`).send({ estado: 'entregado' });
    expect((await como('pia').put(ruta).send({ estrellas: 5 })).status).toBe(403);
    await como('beto').post('/api/usuarios/perfil').send({ nombre: 'Beto', rol: 'comprador' });
    expect((await como('beto').put(ruta).send({ estrellas: 1 })).status).toBe(404);
    expect((await como('ana').put(ruta).send({ estrellas: 6 })).status).toBe(400);
    expect((await como('ana').put(ruta).send({ estrellas: 5 })).status).toBe(200);
    // Calificar otra vez cambia la opinión, no suma otra.
    expect((await como('ana').put(ruta).send({ estrellas: 4 })).status).toBe(200);
    expect((await como('ana').get('/api/calificaciones')).body).toEqual({
      productores: [{ productor, promedio: 4, total: 1 }],
      mias: [{ productor, estrellas: 4 }],
    });
    expect((await como('beto').get('/api/calificaciones')).body.mias).toEqual([]);
  });

  it('un repartidor aprobado toma el pedido, lo entrega y recibe estrellas', async () => {
    const crear = (quien: string, nombre: string, rol: string) =>
      como(quien).post('/api/usuarios/perfil').send({ nombre, rol });
    expect((await crear('vera', 'Finca Vera', 'productor')).status).toBe(201);
    expect((await crear('ciro', 'Ciro Prueba', 'comprador')).status).toBe(201);
    expect((await crear('nina', 'Nina Prueba', 'repartidor')).status).toBe(201);

    const producto = (
      await como('vera')
        .post('/api/productos')
        .send({ ...nuevo, nombre: 'Yuca de prueba', clave_idempotencia: 'clave-yuca-1' })
    ).body;
    const pedido = (
      await como('ciro').post('/api/pedidos').send({
        producto_id: producto.id,
        cantidad: 2,
        precio_unitario_centavos: nuevo.precio_centavos,
        clave_idempotencia: 'clave-pedido-reparto',
      })
    ).body;
    const entrega = {
      direccion: 'Calle Inventada 1-23',
      canton: 'Loja, Loja',
      telefono: '0990000000',
      pago: 'al_recibir',
    };
    expect((await como('ciro').put(`/api/pedidos/${pedido.id}/entrega`).send(entrega)).status).toBe(204);
    await como('vera').patch(`/api/pedidos/${pedido.id}/estado`).send({ estado: 'confirmado' });

    // Sin aprobación no ve ni toma nada.
    expect((await como('nina').get('/api/repartos')).body.disponibles).toEqual([]);
    expect((await como('nina').post(`/api/repartos/${pedido.id}/tomar`)).status).toBe(403);
    await pool.query(
      `INSERT INTO repartidores (usuario_id, revision)
       SELECT id, 'aprobado' FROM usuarios WHERE nombre = 'Nina Prueba'
       ON CONFLICT (usuario_id) DO UPDATE SET revision = 'aprobado'`,
    );

    const antes = (await como('nina').get('/api/repartos')).body;
    expect(antes.disponibles).toHaveLength(1);
    expect(antes.disponibles[0]).toMatchObject({ cliente: '', telefono: '' });
    expect((await como('nina').post(`/api/repartos/${pedido.id}/tomar`)).status).toBe(204);
    expect((await como('nina').get('/api/repartos')).body.actual.cliente).toBe('Ciro Prueba');

    // El productor ya no puede darlo por entregado.
    const cerrar = await como('vera').patch(`/api/pedidos/${pedido.id}/estado`).send({ estado: 'entregado' });
    expect(cerrar.status).toBe(409);
    const temprano = await como('ciro').put(`/api/pedidos/${pedido.id}/calificacion-repartidor`).send({ estrellas: 5 });
    expect(temprano.status).toBe(409);

    expect((await como('nina').post(`/api/repartos/${pedido.id}/entregado`)).status).toBe(204);
    // Repetirlo no mueve nada otra vez.
    expect((await como('nina').post(`/api/repartos/${pedido.id}/entregado`)).status).toBe(204);
    expect((await como('nina').get('/api/repartos')).body.hechas).toHaveLength(1);

    const calificar = await como('ciro').put(`/api/pedidos/${pedido.id}/calificacion-repartidor`).send({ estrellas: 4 });
    expect(calificar.status).toBe(200);
    expect((await como('nina').get('/api/repartos')).body).toMatchObject({ estrellas: 4, opiniones: 1 });
    expect((await como('ciro').get('/api/pedidos/entregas')).body.entregas[0]).toMatchObject({
      repartidor: 'Nina Prueba',
      estrellas: 4,
    });
  });

  it('solo el superadministrador cambia roles, y su cuenta no se toca desde la app', async () => {
    for (const quien of ['teo', 'uma']) {
      await como(quien).post('/api/usuarios/perfil').send({ nombre: quien === 'teo' ? 'Teo' : 'Uma', rol: 'comprador' });
    }
    const cliente = await pool.connect();
    try {
      await darAdministrador(cliente as unknown as pg.Client, 'teo@prueba.ec', 'superadmin');
    } finally {
      cliente.release();
    }
    const cuentas = (await como('teo').get('/api/admin/usuarios')).body as { id: string; correo: string }[];
    const idDe = (correo: string) => cuentas.find((u) => u.correo === correo)!.id;
    const rutaRol = (correo: string) => `/api/admin/usuarios/${idDe(correo)}/rol`;

    expect((await como('jefa').patch(rutaRol('uma@prueba.ec')).send({ rol: 'admin' })).status).toBe(403);
    expect((await como('teo').patch(rutaRol('uma@prueba.ec')).send({ rol: 'superadmin' })).status).toBe(400);
    expect((await como('teo').patch(rutaRol('teo@prueba.ec')).send({ rol: 'comprador' })).status).toBe(403);
    expect((await como('teo').patch(rutaRol('ana@prueba.ec')).send({ rol: 'admin' })).status).toBe(409);
    expect((await como('teo').patch(rutaRol('uma@prueba.ec')).send({ rol: 'admin' })).status).toBe(200);
    expect((await como('uma').get('/api/admin/resumen')).status).toBe(200);
    // Un administrador no puede desactivar al superadministrador.
    const apagar = await como('jefa').patch(`/api/admin/usuarios/${idDe('teo@prueba.ec')}`).send({
      activo: false,
      motivo: 'Prueba',
    });
    expect(apagar.status).toBe(403);
    const acciones = (await como('teo').get('/api/admin/acciones')).body;
    expect(acciones[0]).toMatchObject({ accion: 'cambiar_rol', motivo: 'De comprador a admin' });
  });
});
