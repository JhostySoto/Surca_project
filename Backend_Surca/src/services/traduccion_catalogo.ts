import type { Pool } from 'pg';
import type { Traducir } from './traductor.js';

// Los campos que se traducen. Los nombres de fincas, personas y lugares no.
// Los nombres de tabla y columna salen de esta lista, nunca de la persona.
const CAMPOS = [
  { tabla: 'productos', clave: 'id', es: 'nombre', en: 'nombre_en', largo: 250 },
  { tabla: 'productos', clave: 'id', es: 'descripcion', en: 'descripcion_en', largo: 1000 },
  { tabla: 'locales', clave: 'usuario_id', es: 'historia', en: 'historia_en', largo: 600 },
] as const;

/**
 * Traduce lo que todavía no tiene inglés: lo nuevo, lo que se editó y lo que ya
 * estaba antes. Se hace aparte para que guardar no tenga que esperar. Devuelve
 * la función que avisa que puede haber textos nuevos.
 */
export function crearTraduccionDelCatalogo(pool: Pool, traducir: Traducir) {
  let enMarcha: Promise<void> | undefined;
  let otraVez = false;

  async function pasada() {
    for (const c of CAMPOS) {
      const { rows } = await pool.query<{ id: string; texto: string }>(
        `SELECT ${c.clave} AS id, ${c.es} AS texto FROM ${c.tabla} WHERE ${c.en} IS NULL AND ${c.es} <> '' LIMIT 200`,
      );
      for (const fila of rows) {
        const ingles = (await traducir(fila.texto)).slice(0, c.largo);
        // Si mientras tanto cambió el texto, no se guarda la traducción vieja.
        await pool.query(`UPDATE ${c.tabla} SET ${c.en} = $1 WHERE ${c.clave} = $2 AND ${c.es} = $3`, [ingles, fila.id, fila.texto]);
      }
    }
  }

  return function traducirPendientes(): Promise<void> {
    if (enMarcha) {
      otraVez = true;
      return enMarcha;
    }
    enMarcha = (async () => {
      try {
        do {
          otraVez = false;
          await pasada();
        } while (otraVez);
      } catch (error) {
        // Se queda en español y se reintenta en el siguiente aviso.
        console.error(`Traducción pendiente: ${(error as { code?: string }).code ?? (error as Error).name}`);
      } finally {
        enMarcha = undefined;
      }
    })();
    return enMarcha;
  };
}
