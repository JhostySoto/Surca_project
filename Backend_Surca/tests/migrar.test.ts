import { randomBytes } from 'node:crypto';
import { copyFileSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import pg from 'pg';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { CARPETA, migrar, revisar } from '../src/db/migrar.js';

// Necesita un PostgreSQL desechable (ver pedidos.test.ts). Nunca apuntar a Supabase.
const url = process.env.SURCA_TEST_DB_URL;

describe.skipIf(!url)('migraciones', () => {
  const bases: string[] = [];
  const clientes: pg.Client[] = [];
  let admin: pg.Client;

  beforeAll(async () => {
    admin = new pg.Client({ connectionString: url! });
    await admin.connect();
  });

  afterAll(async () => {
    for (const cliente of clientes) await cliente.end();
    for (const base of bases) await admin.query(`DROP DATABASE IF EXISTS ${base} WITH (FORCE)`);
    await admin?.end();
  });

  async function baseVacia() {
    const nombre = `surca_prueba_mig_${randomBytes(4).toString('hex')}`;
    await admin.query(`CREATE DATABASE ${nombre}`);
    bases.push(nombre);
    const destino = new URL(url!);
    destino.pathname = `/${nombre}`;
    const cliente = new pg.Client({ connectionString: destino.toString() });
    await cliente.connect();
    clientes.push(cliente);
    return cliente;
  }

  it('en una base vacía aplica todo una sola vez', async () => {
    const base = await baseVacia();
    expect(await migrar(base)).toEqual(['schema.sql', '002_local_y_presentacion.sql', '003_administrador.sql', '004_mas_categorias.sql', '005_sesiones.sql', '006_repartidor.sql', '007_fotos.sql', '008_repartidor_disponible.sql', '009_revision_fotos.sql', '010_calificaciones.sql']);
    expect(await migrar(base)).toEqual([]);
    await expect(base.query('SELECT * FROM locales')).resolves.toBeDefined();
  });

  it('no repite lo que se ejecutó a mano', async () => {
    const base = await baseVacia();
    const { readFileSync } = await import('node:fs');
    await base.query(readFileSync(join(CARPETA, 'schema.sql'), 'utf8'));
    expect(await revisar(base)).toEqual({
      porAnotar: ['schema.sql'],
      pendientes: ['002_local_y_presentacion.sql', '003_administrador.sql', '004_mas_categorias.sql', '005_sesiones.sql', '006_repartidor.sql', '007_fotos.sql', '008_repartidor_disponible.sql', '009_revision_fotos.sql', '010_calificaciones.sql'],
    });
    expect(await migrar(base)).toEqual(['002_local_y_presentacion.sql', '003_administrador.sql', '004_mas_categorias.sql', '005_sesiones.sql', '006_repartidor.sql', '007_fotos.sql', '008_repartidor_disponible.sql', '009_revision_fotos.sql', '010_calificaciones.sql']);
  });

  it('un cambio con error no deja nada a medias', async () => {
    const carpeta = mkdtempSync(join(tmpdir(), 'surca-mig-'));
    try {
      copyFileSync(join(CARPETA, 'schema.sql'), join(carpeta, 'schema.sql'));
      writeFileSync(join(carpeta, '002_mala.sql'), 'CREATE TABLE a_medias (x int); SELECT * FROM no_existe;');
      const base = await baseVacia();
      await expect(migrar(base, carpeta)).rejects.toThrow('002_mala.sql');
      expect((await base.query("SELECT to_regclass('public.a_medias') AS t")).rows[0].t).toBeNull();
      expect((await revisar(base, carpeta)).pendientes).toEqual(['002_mala.sql']);
    } finally {
      rmSync(carpeta, { recursive: true, force: true });
    }
  });
});
