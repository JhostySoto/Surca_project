import type { ErrorRequestHandler } from 'express';
import { ZodError } from 'zod';
import { ErrorApi } from '../errores.js';
import { ErrorPedido } from '../services/pedidos.js';

// Convierte cualquier error en una respuesta en español, sin detalles internos.
export const manejarErrores: ErrorRequestHandler = (error, _req, res, _next) => {
  if (error instanceof ErrorApi || error instanceof ErrorPedido) {
    res.status(error.status).json({ mensaje: error.message, ...error.detalle });
    return;
  }
  if (error instanceof ZodError) {
    const campo = error.issues[0]?.path.join('.');
    res.status(400).json({ mensaje: campo ? `Revisa el dato «${campo}».` : 'Revisa los datos enviados.' });
    return;
  }
  // express.json marca así un cuerpo mal escrito o demasiado grande.
  const status = (error as { status?: number }).status;
  if (status && status >= 400 && status < 500) {
    res.status(status).json({ mensaje: 'Revisa los datos enviados.' });
    return;
  }
  // Solo el tipo y el código: el mensaje puede traer datos personales (LOPDP).
  const { name, code } = error as { name?: string; code?: string };
  console.error(`Error interno: ${name ?? 'desconocido'} ${code ?? ''}`);
  res.status(500).json({ mensaje: 'Algo salió mal. Intenta de nuevo.' });
};
