import { Router } from 'express';
import rateLimit from 'express-rate-limit';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { limiteEstricto } from '../middleware/limites.js';
import { requiereSesion } from '../middleware/sesion.js';
import type { CorreosDeCuenta } from '../services/correos.js';

const recuperar = z.object({ correo: z.email().max(254) });

/** Los correos de la cuenta con el diseño de Surca. */
export function correosRouter(verificar: VerificarToken, correos?: CorreosDeCuenta) {
  const router = Router();

  // Sin configurar, la app recibe 503 y usa los correos de Firebase.
  const servicio = () => {
    if (!correos) throw new ErrorApi(503, 'El envío de correos de Surca no está configurado.');
    return correos;
  };

  // No más de 3 correos cada 15 minutos al mismo destinatario, venga de donde venga.
  const porDestinatario = rateLimit({
    windowMs: 15 * 60_000,
    limit: 3,
    standardHeaders: 'draft-7',
    legacyHeaders: false,
    message: { mensaje: 'Demasiadas peticiones. Espere un momento e intente de nuevo.' },
    keyGenerator: (req) => String((req.body as { correo?: unknown })?.correo ?? '').trim().toLowerCase(),
    skip: (req) => typeof (req.body as { correo?: unknown })?.correo !== 'string',
  });

  router.post(
    '/correos/verificacion',
    limiteEstricto(3, 10 * 60_000),
    requiereSesion(verificar, { sinVerificar: true }),
    async (req, res) => {
      // El destinatario sale del token, nunca de lo que mande la app.
      if (!req.sesion!.correoVerificado) await servicio().verificacion(req.sesion!.correo);
      res.json({ enviado: true });
    },
  );

  // Se responde igual exista o no la cuenta, para no revelar quién está registrado.
  router.post('/correos/recuperacion', limiteEstricto(5, 15 * 60_000), porDestinatario, async (req, res) => {
    const { correo } = recuperar.parse(req.body);
    await servicio().recuperacion(correo.trim().toLowerCase());
    res.json({ enviado: true });
  });

  return router;
}
