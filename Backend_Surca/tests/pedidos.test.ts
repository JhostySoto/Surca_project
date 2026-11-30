import { randomBytes, randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import mysql, { type Pool, type RowDataPacket } from 'mysql2/promise';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { cambiarEstado, crearPedido } from '../src/services/pedidos.js';

// Necesita un MySQL desechable: SURCA_TEST_DB_URL=mysql://usuario:clave@127.0.0.1:puerto
const url = process.env.SURCA_TEST_DB_URL;
const leer = (ruta: string) => readFileSync(new URL(ruta, import.meta.url), 'utf8');

describe.skipIf(!url)('base de datos: pedidos, inventario y permisos', () => {
  const sufijo = randomBytes(4).toString('hex');
  const base = `surca_prueba_${sufijo}`;
  const usuarioIa = `ia_${sufijo}`;
  const claveIa = randomBytes(18).toString('hex');
  let admin: mysql.Connection;
  let pool: Pool;
  let productor: string;
  let comprador: string;
  let otro: string;
  let producto: string;

  beforeAll(async () => {
    admin = await mysql.createConnection({ uri: url!, multipleStatements: true });
    await admin.query(`CREATE DATABASE ${base}; USE ${base}; ${leer('../db/schema.sql')}`);
    // Los mismos permisos de db/permisos.sql, aplicados a una cuenta temporal.
    const permisos = leer('../db/permisos.sql')
      .split('\n')
      .filter((linea) => linea.startsWith('GRANT') && linea.includes("'surca_ia'"))
      .join('\n')
      .replaceAll('surca.', `${base}.`)
      .replaceAll("'surca_ia'", `'${usuarioIa}'`);
    await admin.query(`CREATE USER '${usuarioIa}'@'%' IDENTIFIED BY '${claveIa}'; ${permisos}`);
    pool = mysql.createPool({ uri: url!, database: base, connectionLimit: 10 });
  });

  afterAll(async () => {
    await pool?.end();
    await admin?.query(`DROP DATABASE IF EXISTS ${base}; DROP USER IF EXISTS '${usuarioIa}'@'%'`);
    await admin?.end();
  });

  async function crearUsuario(rol: 'productor' | 'comprador') {
    const id = randomUUID();
    await pool.query(
      'INSERT INTO usuarios (id, firebase_uid, nombre, correo, rol) VALUES (?, ?, ?, ?, ?)',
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
       VALUES (?, ?, 'Papa simulada', 'tuberculos', 45, 'libra', 10, 'p1')`,
      [producto, productor],
    );
  });

  const inventario = async () => {
    const [filas] = await pool.query<RowDataPacket[]>(
      'SELECT cantidad_disponible AS libre, cantidad_reservada AS apartada FROM productos WHERE id = ?',
      [producto],
    );
    return { libre: filas[0]!.libre, apartada: filas[0]!.apartada };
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
    await pool.query('UPDATE productos SET precio_centavos = 60 WHERE id = ?', [producto]);
    await expect(pedir(1)).rejects.toMatchObject({ status: 409, detalle: { precio_centavos: 60 } });
    const repetido = await pedir(2, 'precio');
    expect(repetido.pedido).toMatchObject({ id: pedido.id, precio_unitario_centavos: 45 });
    expect(await inventario()).toEqual({ libre: 8, apartada: 2 });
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
    const destino = new URL(url!);
    const ia = await mysql.createConnection({
      host: destino.hostname,
      port: Number(destino.port || 3306),
      user: usuarioIa,
      password: claveIa,
      database: base,
    });
    try {
      await expect(ia.query('SELECT * FROM v_demanda_pedidos')).resolves.toBeDefined();
      await expect(ia.query('SELECT id, categoria, unidad FROM productos')).resolves.toBeDefined();
      await expect(ia.query('SELECT * FROM usuarios')).rejects.toMatchObject({ code: 'ER_TABLEACCESS_DENIED_ERROR' });
      await expect(ia.query('SELECT * FROM pedidos')).rejects.toMatchObject({ code: 'ER_TABLEACCESS_DENIED_ERROR' });
      await expect(ia.query('DELETE FROM estimaciones')).rejects.toMatchObject({ code: 'ER_TABLEACCESS_DENIED_ERROR' });
    } finally {
      await ia.end();
    }
  });
});
