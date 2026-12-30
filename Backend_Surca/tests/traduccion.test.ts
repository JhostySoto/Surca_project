import { describe, expect, it } from 'vitest';
import type { Pool } from 'pg';
import { crearTraduccionDelCatalogo } from '../src/services/traduccion_catalogo.js';
import { delGlosario, frases } from '../src/services/traductor.js';

// Base de mentira: un producto sin traducir.
function base() {
  const guardado: unknown[][] = [];
  const pool = {
    query: async (sql: string, datos?: unknown[]) => {
      if (sql.startsWith('UPDATE')) guardado.push(datos!);
      const pendiente = sql.startsWith('SELECT') && sql.includes('nombre_en IS NULL') && !guardado.length;
      return { rows: pendiente ? [{ id: 'p1', texto: 'Tomate' }] : [] };
    },
  } as unknown as Pool;
  return { pool, guardado };
}

describe('traducción del catálogo', () => {
  it('guarda el inglés junto al texto que tradujo', async () => {
    const { pool, guardado } = base();
    await crearTraduccionDelCatalogo(pool, async () => 'Tomato')();
    expect(guardado).toEqual([['Tomato', 'p1', 'Tomate']]);
  });

  it('si el traductor falla no guarda nada ni detiene la API', async () => {
    const { pool, guardado } = base();
    await expect(crearTraduccionDelCatalogo(pool, async () => Promise.reject(new Error('sin modelo')))()).resolves.toBeUndefined();
    expect(guardado).toEqual([]);
  });

  it('usa el glosario con los nombres de aquí', () => {
    expect(delGlosario(' Panela en bloque ')).toContain('Panela block');
    expect(delGlosario('Papá chola')).toBe('Chola potato');
    expect(delGlosario('Tomate riñón')).toBe('Tomato');
    expect(delGlosario('Tomate de árbol')).toBe('Tree tomato');
    expect(delGlosario('Tomate de la huerta')).toBeUndefined();
  });

  it('separa el texto en frases', () => {
    expect(frases('Sembrado en Loja. Sin químicos!\nFresco')).toEqual(['Sembrado en Loja.', 'Sin químicos!', 'Fresco']);
  });
});
