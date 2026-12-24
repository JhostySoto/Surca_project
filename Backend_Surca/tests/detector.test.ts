import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { crearDetector, RUTA_MODELO } from '../src/services/detector_local.js';

// Solo se prueban los dibujos de productos de la app: no se usan imágenes sensibles.
const carpeta = new URL('../../Frontend_Surca/assets/images/productos/', import.meta.url);

describe.skipIf(!existsSync(RUTA_MODELO))('detector de fotos', () => {
  it('no marca las imágenes de productos', async () => {
    const detector = (await crearDetector())!;
    for (const nombre of readdirSync(carpeta)) {
      expect(await detector(readFileSync(new URL(nombre, carpeta)), 'image/jpeg'), nombre).toBeNull();
    }
  }, 60_000);

  it('rechaza un archivo que no se puede leer', async () => {
    const detector = (await crearDetector())!;
    await expect(detector(Buffer.from([0xff, 0xd8, 0xff, 0]), 'image/jpeg')).rejects.toThrow();
  }, 60_000);
});
