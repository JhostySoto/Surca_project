import { existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

// Modelo libre opus-mt-es-en (Helsinki-NLP, convertido por Xenova). Corre en este
// mismo servidor: los textos no salen a ninguna otra empresa. Se descarga aparte
// con pnpm modelo:traductor.
export const CARPETA_MODELOS = fileURLToPath(new URL('../../modelos/', import.meta.url));
export const MODELO = 'opus-mt-es-en';

export type Traducir = (texto: string) => Promise<string>;

// Nombres de aquí que el modelo traduce mal. Solo se usan cuando el texto es
// exactamente uno de ellos (el nombre del producto); se pueden ir agregando.
const GLOSARIO = new Map([
  ['papa', 'Potato'],
  ['papa chola', 'Chola potato'],
  ['yuca', 'Cassava'],
  ['habas', 'Broad beans'],
  ['tomate riñon', 'Tomato'],
  ['tomate de arbol', 'Tree tomato'],
  ['panela', 'Panela (unrefined cane sugar)'],
  ['panela en bloque', 'Panela block (unrefined cane sugar)'],
  ['panela molida', 'Ground panela (unrefined cane sugar)'],
  ['melloco', 'Melloco (Andean tuber)'],
  ['mellocos', 'Mellocos (Andean tubers)'],
  ['choclo', 'Fresh corn'],
  ['mote', 'Hominy'],
  ['naranjilla', 'Naranjilla'],
]);

// Sin tildes (la ñ se queda), para que «Papá chola» también se reconozca.
const sinTildes = (texto: string) => texto.trim().toLowerCase().normalize('NFD').replace(/\u0301/g, '').normalize('NFC');

export const delGlosario = (texto: string) => GLOSARIO.get(sinTildes(texto));

/** El modelo traduce mejor frase por frase que un párrafo entero. */
export const frases = (texto: string) => texto.split(/(?<=[.!?…])\s+|\n+/).map((f) => f.trim()).filter(Boolean);

export async function crearTraductor(): Promise<Traducir | undefined> {
  if (!existsSync(`${CARPETA_MODELOS}${MODELO}/onnx/encoder_model_quantized.onnx`)) return undefined;
  const { env, pipeline } = await import('@huggingface/transformers');
  // Solo el modelo de la carpeta: nunca se baja nada mientras la API funciona.
  env.allowRemoteModels = false;
  env.localModelPath = CARPETA_MODELOS;
  const traducir = await pipeline('translation', MODELO, { dtype: 'q8' });
  return async (texto) => {
    const conocido = delGlosario(texto);
    if (conocido) return conocido;
    const partes: string[] = [];
    for (const frase of frases(texto)) {
      const [salida] = (await traducir(frase)) as { translation_text: string }[];
      partes.push(salida!.translation_text);
    }
    return partes.join(' ');
  };
}
