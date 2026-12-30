// Baja el modelo de traducción (unos 120 MB) a modelos/. Se usa una sola vez.
import { mkdir, writeFile } from 'node:fs/promises';
import { dirname } from 'node:path';
import { CARPETA_MODELOS, MODELO } from './traductor.js';

const ORIGEN = `https://huggingface.co/Xenova/${MODELO}/resolve/main`;
const ARCHIVOS = [
  'config.json',
  'generation_config.json',
  'tokenizer.json',
  'tokenizer_config.json',
  'onnx/decoder_model_merged_quantized.onnx',
  'onnx/encoder_model_quantized.onnx',
];

for (const archivo of ARCHIVOS) {
  console.log(`Bajando ${archivo}…`);
  const respuesta = await fetch(`${ORIGEN}/${archivo}`);
  if (!respuesta.ok) throw new Error(`No se pudo bajar ${archivo} (${respuesta.status})`);
  const destino = `${CARPETA_MODELOS}${MODELO}/${archivo}`;
  await mkdir(dirname(destino), { recursive: true });
  await writeFile(destino, Buffer.from(await respuesta.arrayBuffer()));
}
console.log('Listo. Reinicie la API.');
