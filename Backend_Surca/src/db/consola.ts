// Lo común de los comandos de administración: a qué base conectar y pedir la contraseña.
import { readFileSync } from 'node:fs';
import { createInterface } from 'node:readline';
import { Writable } from 'node:stream';
import { parse } from 'dotenv';
import type pg from 'pg';

export function destino(cual: string): pg.ClientConfig {
  if (cual === 'local') {
    const port = Number(process.env.SURCA_LOCAL_PUERTO ?? 5432);
    return { host: '127.0.0.1', port, database: 'surca', user: 'postgres' };
  }
  // La dirección de Supabase sale del archivo .env, no de variables puestas en la terminal.
  const env = parse(readFileSync(new URL('../../.env', import.meta.url)));
  const url = new URL(env.DATABASE_URL ?? '');
  if (!url.hostname.endsWith('.supabase.com')) {
    throw new Error('El DATABASE_URL de .env no apunta a Supabase.');
  }
  return {
    host: url.hostname,
    port: Number(url.port || 5432),
    database: url.pathname.slice(1),
    // La misma referencia del proyecto, pero con la cuenta de administración.
    user: decodeURIComponent(url.username).replace(/^[^.]+/, 'postgres'),
    // Va cifrada; validar el certificado de Supabase está pendiente.
    ssl: { rejectUnauthorized: false },
  };
}

/** Preguntas por la terminal. Lo que se escribe como secreto no se muestra. */
export function abrirConsola() {
  let oculto = false;
  const salida = new Writable({
    write(texto, _codificacion, seguir) {
      if (!oculto) process.stdout.write(texto);
      seguir();
    },
  });
  const lector = createInterface({ input: process.stdin, output: salida, terminal: process.stdin.isTTY });
  const lineas = lector[Symbol.asyncIterator]();
  return {
    async preguntar(texto: string, secreto = false) {
      process.stdout.write(texto);
      oculto = secreto;
      const { value } = await lineas.next();
      oculto = false;
      if (secreto) process.stdout.write('\n');
      return (value ?? '') as string;
    },
    cerrar: () => lector.close(),
  };
}

export const confirma = (respuesta: string) => ['si', 'sí'].includes(respuesta.trim().toLowerCase());
