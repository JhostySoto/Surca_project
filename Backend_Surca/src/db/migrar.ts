import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import type { Client } from 'pg';

// Aplica en orden los cambios de la carpeta db/ que la base todavía no tiene:
// primero schema.sql y luego 002_..., 003_...  permisos.sql no entra (lleva contraseñas).

export const CARPETA = fileURLToPath(new URL('../../db/', import.meta.url));

// Cambios que pudieron ejecutarse a mano antes de existir este registro, y la tabla que lo prueba.
const EJECUTADOS_A_MANO: Record<string, string> = {
  'schema.sql': 'public.usuarios',
  '002_local_y_presentacion.sql': 'public.locales',
};

const archivos = (carpeta: string) => [
  'schema.sql',
  ...readdirSync(carpeta)
    .filter((nombre) => /^\d{3}_.+\.sql$/.test(nombre))
    .sort(),
];

const existe = async (base: Client, tabla: string) =>
  (await base.query('SELECT to_regclass($1) IS NOT NULL AS si', [tabla])).rows[0].si as boolean;

/** Qué falta aplicar y qué ya estaba hecho pero sin anotar. No cambia nada. */
export async function revisar(base: Client, carpeta = CARPETA) {
  const anotados = new Set<string>(
    (await existe(base, 'public.migraciones'))
      ? (await base.query('SELECT archivo FROM migraciones')).rows.map((f) => f.archivo)
      : [],
  );
  const porAnotar: string[] = [];
  const pendientes: string[] = [];
  for (const archivo of archivos(carpeta)) {
    if (anotados.has(archivo)) continue;
    const tabla = EJECUTADOS_A_MANO[archivo];
    if (tabla && (await existe(base, tabla))) porAnotar.push(archivo);
    else pendientes.push(archivo);
  }
  return { porAnotar, pendientes };
}

const anotar = (base: Client, archivo: string) =>
  base.query('INSERT INTO migraciones (archivo) VALUES ($1)', [archivo]);

/** Aplica lo pendiente. Cada archivo entra completo o no entra. */
export async function migrar(base: Client, carpeta = CARPETA) {
  const { porAnotar, pendientes } = await revisar(base, carpeta);
  // Seguridad por filas sin políticas: solo la administración ve este registro.
  await base.query(`
    CREATE TABLE IF NOT EXISTS migraciones (
      archivo     varchar(120) PRIMARY KEY,
      aplicada_en timestamptz  NOT NULL DEFAULT now()
    );
    ALTER TABLE migraciones ENABLE ROW LEVEL SECURITY;`);
  for (const archivo of porAnotar) await anotar(base, archivo);

  for (const archivo of pendientes) {
    await base.query('BEGIN');
    try {
      await base.query(readFileSync(join(carpeta, archivo), 'utf8'));
      await anotar(base, archivo);
      await base.query('COMMIT');
    } catch (error) {
      await base.query('ROLLBACK');
      throw new Error(`Falló ${archivo}, no se aplicó nada de ese archivo: ${(error as Error).message}`);
    }
  }
  return pendientes;
}
