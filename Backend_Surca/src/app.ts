import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import type { Pool } from 'pg';
import type { VerificarToken } from './auth/firebase.js';
import { demandaRouter } from './routes/demanda.js';
import { adminRouter } from './routes/admin.js';
import { calificacionesRouter } from './routes/calificaciones.js';
import { entregasRouter } from './routes/entregas.js';
import { correosRouter } from './routes/correos.js';
import type { CorreosDeCuenta } from './services/correos.js';
import { fotosRouter } from './routes/fotos.js';
import type { RevisarFoto } from './services/revision_fotos.js';
import { manejarErrores } from './middleware/errores.js';
import { localesRouter } from './routes/locales.js';
import { pedidosRouter } from './routes/pedidos.js';
import { productosRouter } from './routes/productos.js';
import { repartidoresRouter } from './routes/repartidores.js';
import { usuariosRouter } from './routes/usuarios.js';
import { healthRouter } from './routes/health.js';
import { sinScripts } from './middleware/sin_scripts.js';
import { limiteGeneral, limiteFallosSesion } from './middleware/limites.js';

interface OpcionesApp {
  // Peticiones por minuto y por IP en toda la API.
  limitePorMinuto?: number;
  /** Respuestas 401 que admite una IP en 15 minutos. */
  fallosDeSesion?: number;
  // Páginas web autorizadas a llamar la API desde un navegador. Sin lista, queda abierto (solo desarrollo).
  origenes?: string[];
  // Cantidad de proxies de confianza delante de la API (Render, servidor de la universidad).
  proxies?: number;
  // Sin base ni verificador solo responde /salud (así se prueba sin PostgreSQL).
  pool?: Pool;
  verificar?: VerificarToken;
  /** Detector de fotos sospechosas. Sin él no se revisa nada. */
  revisarFoto?: RevisarFoto;
  /** Envío de correos con el diseño de Surca. Sin él, los manda Firebase. */
  correos?: CorreosDeCuenta;
  /** Se llama cuando se guardó un producto o un local, para traducirlo. */
  alGuardarTextos?: () => unknown;
}

// La app se separa del servidor para poder probarla sin abrir un puerto.
export function crearApp(opciones: OpcionesApp = {}) {
  const app = express();
  // Detrás de un proxy, sin esto todas las peticiones parecerían venir de la misma IP.
  if (opciones.proxies) app.set('trust proxy', opciones.proxies);

  app.use(helmet());
  app.use(opciones.origenes?.length ? cors({ origin: opciones.origenes }) : cors());
  app.use(limiteGeneral(opciones.limitePorMinuto));
  app.use(limiteFallosSesion(opciones.fallosDeSesion));
  app.use(express.json());
  app.use(sinScripts);

  const { alGuardarTextos } = opciones;
  if (alGuardarTextos) {
    app.use(['/api/productos', '/api/productores'], (req, res, next) => {
      if (req.method !== 'GET') res.on('finish', () => void (res.statusCode < 300 && alGuardarTextos()));
      next();
    });
  }

  app.use('/api', healthRouter);
  if (opciones.verificar) app.use('/api', correosRouter(opciones.verificar, opciones.correos));
  if (opciones.pool && opciones.verificar) {
    app.use('/api', usuariosRouter(opciones.pool, opciones.verificar));
    app.use('/api', productosRouter(opciones.pool, opciones.verificar));
    app.use('/api', demandaRouter(opciones.pool, opciones.verificar));
    app.use('/api', pedidosRouter(opciones.pool, opciones.verificar));
    app.use('/api', localesRouter(opciones.pool, opciones.verificar));
    app.use('/api', calificacionesRouter(opciones.pool, opciones.verificar));
    app.use('/api', entregasRouter(opciones.pool, opciones.verificar));
    app.use('/api', repartidoresRouter(opciones.pool, opciones.verificar));
    app.use('/api', fotosRouter(opciones.pool, opciones.verificar, opciones.revisarFoto));
    app.use('/api', adminRouter(opciones.pool, opciones.verificar));
  }
  app.use(manejarErrores);

  return app;
}
