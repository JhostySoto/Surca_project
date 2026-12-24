import { existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import type { RevisarFoto } from './revision_fotos.js';

// Modelo gratuito image-safety-classifier-s (OwenElliott, licencia MIT). Corre en este mismo
// servidor: las fotos no salen a ninguna otra empresa. Reconoce contenido sexual y gore;
// NO reconoce peleas ni armas. Se descarga aparte (ver README).
export const RUTA_MODELO = fileURLToPath(new URL('../../modelos/image-safety-classifier-s.onnx', import.meta.url));

/** Desde esta probabilidad la foto espera al administrador. Con 0.3 el dibujo del plátano (0.40) daba falsa alarma. */
export const UMBRAL = 0.5;
const LADO = 224;

export async function crearDetector(ruta = RUTA_MODELO): Promise<RevisarFoto | undefined> {
  if (!existsSync(ruta)) return undefined;
  const [ort, { default: sharp }] = await Promise.all([import('onnxruntime-node'), import('sharp')]);
  const sesion = await ort.InferenceSession.create(ruta);
  return async (datos) => {
    const imagen = sharp(datos, { limitInputPixels: 40_000_000 });
    // De una animación solo se vería el primer cuadro: la mira una persona.
    if (((await imagen.metadata()).pages ?? 1) > 1) throw new Error('imagen animada');
    const pixeles = await imagen
      .rotate()
      .flatten({ background: '#ffffff' })
      .toColourspace('srgb')
      .resize(LADO, LADO, { fit: 'fill', kernel: 'linear' })
      .raw()
      .toBuffer();
    // El modelo pide primero todo el rojo, luego el verde y luego el azul, de 0 a 255.
    const entrada = new Float32Array(3 * LADO * LADO);
    for (let i = 0; i < LADO * LADO; i++) {
      for (let c = 0; c < 3; c++) entrada[c * LADO * LADO + i] = pixeles[i * 3 + c]!;
    }
    const salida = await sesion.run({ image: new ort.Tensor('float32', entrada, [1, 3, LADO, LADO]) });
    // Orden de las clases según el autor: gore, sexual, sin problema.
    const [gore, sexual] = salida.probabilities!.data as Float32Array;
    const peor = Math.max(gore!, sexual!);
    if (peor < UMBRAL) return null;
    return { motivo: sexual! >= gore! ? 'sexual' : 'violencia', puntaje: peor * 100 };
  };
}
