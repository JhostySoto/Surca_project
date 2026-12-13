import rateLimit, { ipKeyGenerator } from 'express-rate-limit';

// Respuesta común cuando alguien supera el límite de peticiones.
const respuesta = { mensaje: 'Demasiadas peticiones. Espere un momento e intente de nuevo.' };

// Límite general para toda la API, por IP.
export function limiteGeneral(max = 100, ventanaMs = 60_000) {
  return rateLimit({
    windowMs: ventanaMs,
    limit: max,
    standardHeaders: 'draft-7',
    legacyHeaders: false,
    message: respuesta,
  });
}

// Frena a quien prueba tokens o sesiones que no sirven. Solo cuentan los 401,
// por IP; al llegar al máximo se rechaza esa IP hasta que pase la ventana.
export function limiteFallosSesion(max = 20, ventanaMs = 15 * 60_000) {
  return rateLimit({
    windowMs: ventanaMs,
    limit: max,
    standardHeaders: 'draft-7',
    legacyHeaders: false,
    message: respuesta,
    // Sin token no se está probando ninguno: de eso se ocupa el límite general.
    skip: (req) => !req.headers.authorization,
    skipSuccessfulRequests: true,
    requestWasSuccessful: (_req, res) => res.statusCode !== 401,
  });
}

// Límite más estricto para rutas sensibles (iniciar sesión, crear pedidos).
// Si ya hay un usuario verificado se cuenta por usuario, si no, por IP.
export function limiteEstricto(max = 10, ventanaMs = 60_000) {
  return rateLimit({
    windowMs: ventanaMs,
    limit: max,
    standardHeaders: 'draft-7',
    legacyHeaders: false,
    message: respuesta,
    keyGenerator: (req) => {
      const usuario = (req as { usuarioId?: string }).usuarioId;
      // ipKeyGenerator agrupa las direcciones IPv6 de una misma red.
      return usuario ? `u:${usuario}` : `ip:${ipKeyGenerator(req.ip ?? '')}`;
    },
  });
}
