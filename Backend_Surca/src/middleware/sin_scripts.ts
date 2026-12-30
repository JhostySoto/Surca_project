import type { RequestHandler } from 'express';
import { ErrorApi } from '../errores.js';

// Surca no guarda HTML ni código en ningún campo: lo que lo parezca se rechaza
// antes de llegar a las rutas y a la base. Es una defensa más; además las
// consultas van con parámetros, la app muestra todo como texto y los correos
// escapan los nombres.
const CODIGO = /<\s*[a-z!/?]|javascript\s*:|vbscript\s*:|data\s*:\s*text\/html/i;

function traeCodigo(valor: unknown, nivel = 0): boolean {
  if (typeof valor === 'string') return CODIGO.test(valor);
  // Las fotos llegan como bytes y se revisan aparte.
  if (!valor || typeof valor !== 'object' || Buffer.isBuffer(valor)) return false;
  // Nadie manda datos tan anidados: se rechaza en vez de recorrerlos.
  if (nivel > 6) return true;
  return Object.entries(valor).some(([clave, v]) => CODIGO.test(clave) || traeCodigo(v, nivel + 1));
}

export const sinScripts: RequestHandler = (req, _res, next) => {
  if (traeCodigo(req.body)) throw new ErrorApi(400, 'No se permite código ni etiquetas HTML en los datos.');
  next();
};
