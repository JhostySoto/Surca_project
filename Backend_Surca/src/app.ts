import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import type { Pool } from 'pg';
import type { VerificarToken } from './auth/firebase.js';
import { adminRouter } from './routes/admin.js';
import { manejarErrores } from './middleware/errores.js';
import { localesRouter } from './routes/locales.js';
import { pedidosRouter } from './routes/pedidos.js';
import { productosRouter } from './routes/productos.js';
import { usuariosRouter } from './routes/usuarios.js';
import { healthRouter } from './routes/health.js';
import { limiteGeneral, limiteFallosSesion } from './middleware/limites.js';

interface OpcionesApp {
  // Peticiones por minuto y por IP en toda la API.
  limitePorMinuto?: number;
  /** Respuestas 401 que admite una IP en 15 minutos. */
  fallosDeSesion?: number;
  // Cantidad de proxies de confianza delante de la API (Render, servidor de la universidad).
  proxies?: number;
  // Sin base ni verificador solo responde /salud (así se prueba sin PostgreSQL).
  pool?: Pool;
  verificar?: VerificarToken;
}

// La app se separa del servidor para poder probarla sin abrir un puerto.
export function crearApp(opciones: OpcionesApp = {}) {
  const app = express();
  // Detrás de un proxy, sin esto todas las peticiones parecerían venir de la misma IP.
  if (opciones.proxies) app.set('trust proxy', opciones.proxies);

  app.use(helmet());
  app.use(cors());
  app.use(limiteGeneral(opciones.limitePorMinuto));
  app.use(limiteFallosSesion(opciones.fallosDeSesion));
  app.use(express.json());

  app.use('/api', healthRouter);
  if (opciones.pool && opciones.verificar) {
    app.use('/api', usuariosRouter(opciones.pool, opciones.verificar));
    app.use('/api', productosRouter(opciones.pool, opciones.verificar));
    app.use('/api', pedidosRouter(opciones.pool, opciones.verificar));
    app.use('/api', localesRouter(opciones.pool, opciones.verificar));
    app.use('/api', adminRouter(opciones.pool, opciones.verificar));
  }
  app.use(manejarErrores);

  return app;
}
