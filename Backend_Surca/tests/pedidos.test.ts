import { randomBytes, randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import pg from 'pg';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { cambiarEstado, crearPedido } from '../src/services/pedidos.js';

// Necesita un PostgreSQL desechable con una cuenta administradora:
// SURCA_TEST_DB_URL=postgres://usuario:clave@127.0.0.1:puerto/postgres
const url = process.env.SURCA_TEST_DB_URL;
const leer = (ruta: string) => readFileSync(new URL(ruta, import.meta.url), 'utf8');

/** La misma dirección con otra base de datos o con otra cuenta. */
function direccion(cambios: { base?: string; usuario?: string; clave?: string }) {
  const destino = new URL(url!);
  if (cambios.base) destino.pathname = `/${cambios.base}`;
  if (cambios.usuario) destino.username = cambios.usuario;
  if (cambios.clave) destino.password = cambios.clave;
  return destino.toString();
}

describe.skipIf(!url)('base de datos: pedidos, inventario y permisos', () => {
  const sufijo = randomBytes(4).toString('hex');
  const base = `surca_prueba_${sufijo}`;
  const cuentaApi = `api_${sufijo}`;
  const cuentaIa = `ia_${sufijo}`;
  const cuentaSinPolitica = `sin_${sufijo}`;
  const claveApi = randomBytes(18).toString('hex');
  const claveIa = randomBytes(18).toString('hex');
  const claveSin = randomBytes(18).toString('hex');
  let admin: pg.Client;
  let adminBase: pg.Client;
  let pool: pg.Pool;
  let productor: string;
  let comprador: string;
  let otro: string;
  let producto: string;

  beforeAll(async () => {
    admin = new pg.Client({ connectionString: url! });
    await admin.connect();
    await admin.query(`CREATE DATABASE ${base}`);
    adminBase = new pg.Client({ connectionString: direccion({ base }) });
    await adminBase.connect();
    await adminBase.query(leer('../db/schema.sql'));
    // Los mismos permisos de db/permisos.sql, aplicados a cuentas temporales.
    const permisos = leer('../db/permisos.sql')
      .replaceAll('surca_api', cuentaApi)
      .replaceAll('surca_ia', cuentaIa)
      .replaceAll('CAMBIAR_API', claveApi)
      .replaceAll('CAMBIAR_IA', claveIa);
    await adminBase.query(permisos);
    await adminBase.query(leer('../db/002_local_y_presentacion.sql').replaceAll('surca_api', cuentaApi));
    await adminBase.query(leer('../db/003_administrador.sql').replaceAll('surca_api', cuentaApi));
    await adminBase.query(leer('../db/005_sesiones.sql'));
    await adminBase.query(leer('../db/006_repartidor.sql'));
    await adminBase.query(leer('../db/007_fotos.sql'));
    // Una cuenta con permiso de lectura pero sin política, para comprobar la seguridad por filas.
    await adminBase.query(`
      CREATE ROLE ${cuentaSinPolitica} LOGIN PASSWORD '${claveSin}';
      GRANT USAGE ON SCHEMA public TO ${cuentaSinPolitica};
      GRANT SELECT ON usuarios TO ${cuentaSinPolitica};`);
    // La API de prueba entra con la cuenta limitada, igual que en producción.
    pool = new pg.Pool({
      connectionString: direccion({ base, usuario: cuentaApi, clave: claveApi }),
      max: 10,
    });
  });

  afterAll(async () => {
    await pool?.end();
    if (adminBase) {
      for (const cuenta of [cuentaApi, cuentaIa, cuentaSinPolitica]) {
        await adminBase.query(`DROP OWNED BY ${cuenta}; DROP ROLE IF EXISTS ${cuenta}`);
      }
      await adminBase.end();
    }
    await admin?.query(`DROP DATABASE IF EXISTS ${base} WITH (FORCE)`);
    await admin?.end();
  });

  async function crearUsuario(rol: 'productor' | 'comprador') {
    const id = randomUUID();
    await pool.query(
      'INSERT INTO usuarios (id, firebase_uid, nombre, correo, rol) VALUES ($1, $2, $3, $4, $5)',
      [id, `uid-${id}`, 'Persona simulada', `${id}@ejemplo.test`, rol],
    );
    return id;
  }

  beforeEach(async () => {
    await pool.query('DELETE FROM pedidos');
    await pool.query('DELETE FROM productos');
    await pool.query('DELETE FROM usuarios');
    productor = await crearUsuario('productor');
    comprador = await crearUsuario('comprador');
    otro = await crearUsuario('comprador');
    producto = randomUUID();
    await pool.query(
      `INSERT INTO productos (id, productor_id, nombre, categoria, precio_centavos, unidad,
         cantidad_disponible, clave_idempotencia)
       VALUES ($1, $2, 'Papa simulada', 'tuberculos', 45, 'libra', 10, 'p1')`,
      [producto, productor],
    );
  });

  const inventario = async () => {
    const { rows } = await pool.query(
      'SELECT cantidad_disponible AS libre, cantidad_reservada AS apartada FROM productos WHERE id = $1',
      [producto],
    );
    return { libre: rows[0]!.libre, apartada: rows[0]!.apartada };
  };

  const pedir = (cantidad: number, clave: string = randomUUID(), quien = comprador) =>
    crearPedido(pool, {
      compradorId: quien,
      productoId: producto,
      cantidad,
      precioVistoCentavos: 45,
      claveIdempotencia: clave,
    });

  it('crea el pedido, calcula el total y aparta las unidades', async () => {
    const { pedido, repetido } = await pedir(4);
    expect(repetido).toBe(false);
    expect(pedido).toMatchObject({ estado: 'enviado', total_centavos: 180, producto: 'Papa simulada' });
    expect(await inventario()).toEqual({ libre: 6, apartada: 4 });
  });

  it('la misma clave enviada a la vez crea un solo pedido, aunque agote el producto', async () => {
    const respuestas = await Promise.all(Array.from({ length: 5 }, () => pedir(10, 'misma')));
    expect(new Set(respuestas.map((r) => r.pedido.id)).size).toBe(1);
    expect(respuestas.filter((r) => !r.repetido)).toHaveLength(1);
    expect(await inventario()).toEqual({ libre: 0, apartada: 10 });
  });

  it('dos compradores no se quedan con las mismas unidades', async () => {
    const respuestas = await Promise.allSettled([pedir(7), pedir(7, 'b', otro)]);
    expect(respuestas.filter((r) => r.status === 'fulfilled')).toHaveLength(1);
    const fallo = respuestas.find((r) => r.status === 'rejected') as PromiseRejectedResult;
    expect(fallo.reason).toMatchObject({ status: 409, detalle: { disponible: 3 } });
    expect(await inventario()).toEqual({ libre: 3, apartada: 7 });
  });

  it('el pedido conserva el precio aunque la publicación cambie', async () => {
    const { pedido } = await pedir(2, 'precio');
    await pool.query('UPDATE productos SET precio_centavos = 60 WHERE id = $1', [producto]);
    await expect(pedir(1)).rejects.toMatchObject({ status: 409, detalle: { precio_centavos: 60 } });
    const repetido = await pedir(2, 'precio');
    expect(repetido.pedido).toMatchObject({ id: pedido.id, precio_unitario_centavos: 45 });
    expect(await inventario()).toEqual({ libre: 8, apartada: 2 });
  });

  it('un identificador que no es válido se responde como un producto inexistente', async () => {
    await expect(
      crearPedido(pool, {
        compradorId: comprador,
        productoId: 'no-es-un-uuid',
        cantidad: 1,
        precioVistoCentavos: 45,
        claveIdempotencia: 'x',
      }),
    ).rejects.toMatchObject({ status: 404 });
    await expect(
      cambiarEstado(pool, { pedidoId: 'tampoco', productorId: productor, estado: 'confirmado' }),
    ).rejects.toMatchObject({ status: 404 });
  });

  it('rechazar devuelve las unidades una sola vez', async () => {
    const { pedido } = await pedir(4);
    const rechazo = { pedidoId: pedido.id, productorId: productor, estado: 'rechazado' as const };
    await Promise.all([cambiarEstado(pool, rechazo), cambiarEstado(pool, rechazo)]);
    expect(await inventario()).toEqual({ libre: 10, apartada: 0 });
    await expect(cambiarEstado(pool, { ...rechazo, estado: 'confirmado' })).rejects.toMatchObject({ status: 409 });
  });

  it('confirmar y entregar libera lo apartado', async () => {
    const { pedido } = await pedir(4);
    const datos = { pedidoId: pedido.id, productorId: productor };
    await expect(cambiarEstado(pool, { ...datos, estado: 'entregado' })).rejects.toMatchObject({ status: 409 });
    await cambiarEstado(pool, { ...datos, estado: 'confirmado' });
    expect(await inventario()).toEqual({ libre: 6, apartada: 4 });
    await cambiarEstado(pool, { ...datos, estado: 'entregado' });
    expect(await inventario()).toEqual({ libre: 6, apartada: 0 });
  });

  it('nadie más que el dueño cambia el pedido', async () => {
    const { pedido } = await pedir(1);
    const ajeno = await crearUsuario('productor');
    await expect(
      cambiarEstado(pool, { pedidoId: pedido.id, productorId: ajeno, estado: 'confirmado' }),
    ).rejects.toMatchObject({ status: 404 });
  });

  it('la cuenta del modelo no lee usuarios ni pedidos, ni borra', async () => {
    const ia = new pg.Client({ connectionString: direccion({ base, usuario: cuentaIa, clave: claveIa }) });
    await ia.connect();
    try {
      await expect(ia.query('SELECT * FROM v_demanda_pedidos')).resolves.toBeDefined();
      await expect(ia.query('SELECT id, categoria, unidad FROM productos')).resolves.toBeDefined();
      // 42501 es "permiso denegado".
      await expect(ia.query('SELECT * FROM productos')).rejects.toMatchObject({ code: '42501' });
      await expect(ia.query('SELECT * FROM usuarios')).rejects.toMatchObject({ code: '42501' });
      await expect(ia.query('SELECT * FROM pedidos')).rejects.toMatchObject({ code: '42501' });
      await expect(ia.query('DELETE FROM estimaciones')).rejects.toMatchObject({ code: '42501' });
    } finally {
      await ia.end();
    }
  });

  it('la seguridad por filas está activa y una cuenta sin política no ve nada', async () => {
    const { rows } = await pool.query(
      `SELECT relname FROM pg_class
        WHERE relname IN ('usuarios', 'productos', 'pedidos', 'estimaciones') AND relrowsecurity`,
    );
    expect(rows).toHaveLength(4);

    const sin = new pg.Client({
      connectionString: direccion({ base, usuario: cuentaSinPolitica, clave: claveSin }),
    });
    await sin.connect();
    try {
      // La cuenta tiene permiso de lectura, pero sin política la tabla le aparece vacía.
      expect((await sin.query('SELECT * FROM usuarios')).rows).toHaveLength(0);
    } finally {
      await sin.end();
    }
    expect((await pool.query('SELECT * FROM usuarios')).rows.length).toBeGreaterThan(0);
  });
});
