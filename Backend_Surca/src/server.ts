import { crearApp } from './app.js';
import { crearVerificador } from './auth/firebase.js';
import { env } from './config/env.js';
import { pool } from './db/pool.js';

crearApp({
  proxies: env.TRUST_PROXY,
  pool,
  verificar: crearVerificador(env.FIREBASE_PROJECT_ID),
}).listen(env.PORT, () => {
  console.log(`API de Surca escuchando en http://localhost:${env.PORT}/api`);
});
