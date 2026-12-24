import type { PoolClient } from 'pg';

export interface Sospecha {
  motivo: 'violencia' | 'sexual' | 'sin_revisar';
  /** De 0 a 100. */
  puntaje: number;
}

// El detector se elige aparte: recibe la foto y dice si hay algo que deba mirar una persona.
// Todavía no hay ninguno conectado, así que las fotos se publican como antes.
export type RevisarFoto = (datos: Buffer, tipo: string) => Promise<Sospecha | null>;

/** Si el detector falla, la foto no se publica sola: la mira el administrador. */
export async function revisar(detector: RevisarFoto, datos: Buffer, tipo: string): Promise<Sospecha | null> {
  try {
    return await detector(datos, tipo);
  } catch (error) {
    console.error('No se pudo revisar una foto:', (error as Error).message);
    return { motivo: 'sin_revisar', puntaje: 0 };
  }
}

/**
 * Se llama dentro del cambio de foto. Una sospechosa oculta el producto y deja la alerta;
 * una foto limpia reemplaza a la que esperaba revisión y devuelve la visibilidad de antes.
 */
export async function anotarRevision(con: PoolClient, productoId: string, fotoId: string, sospecha: Sospecha | null) {
  const { rows } = await con.query(
    'SELECT coalesce(presentacion_de, id) AS id FROM productos WHERE id = $1',
    [productoId],
  );
  const principal = rows[0].id as string;
  const antes = await con.query(
    `DELETE FROM alertas_contenido WHERE producto_id = $1 AND estado = 'pendiente' RETURNING estaba_bloqueado`,
    [principal],
  );
  if (!sospecha && !antes.rowCount) return;
  const estabaBloqueado =
    antes.rows[0]?.estaba_bloqueado ??
    (await con.query('SELECT bloqueado FROM productos WHERE id = $1', [principal])).rows[0].bloqueado;
  await con.query('UPDATE productos SET bloqueado = $1 WHERE id = $2 OR presentacion_de = $2', [
    sospecha ? true : estabaBloqueado,
    principal,
  ]);
  if (!sospecha) return;
  await con.query(
    `INSERT INTO alertas_contenido (producto_id, foto_id, motivo, puntaje, estaba_bloqueado)
     VALUES ($1, $2, $3, $4, $5)`,
    [principal, fotoId, sospecha.motivo, Math.round(sospecha.puntaje), estabaBloqueado],
  );
}
