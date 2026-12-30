import { crearApp } from './app.js';
import { crearVerificador } from './auth/firebase.js';
import { env } from './config/env.js';
import { pool } from './db/pool.js';
import { crearDetector } from './services/detector_local.js';
import { crearCorreos } from './services/correos.js';
import { crearTraductor } from './services/traductor.js';
import { crearTraduccionDelCatalogo } from './services/traduccion_catalogo.js';

// La revisión de fotos se enciende solo si está el modelo y la base ya tiene el cambio 009:
// sin la tabla de alertas, subir una foto fallaría.
async function revisionDeFotos() {
  try {
    const { rows } = await pool.query("SELECT to_regclass('public.alertas_contenido') IS NOT NULL AS lista");
    if (!rows[0].lista) {
      console.log('Revisión de fotos apagada: falta aplicar db/009_revision_fotos.sql');
      return undefined;
    }
    const detector = await crearDetector();
    console.log(detector ? 'Revisión de fotos encendida' : 'Revisión de fotos apagada: falta el modelo en modelos/');
    return detector;
  } catch (error) {
    console.error('Revisión de fotos apagada:', (error as Error).message);
    return undefined;
  }
}

// Si la clave o el archivo están mal, la API arranca igual y los correos los manda Firebase.
function correosDeSurca() {
  try {
    const correos = crearCorreos(env, async (correo) => {
      const { rows } = await pool.query<{ nombre: string }>('SELECT nombre FROM usuarios WHERE lower(correo) = lower($1)', [correo]);
      return rows[0]?.nombre;
    });
    console.log(correos ? 'Correos de Surca encendidos' : 'Correos de Surca apagados: faltan datos en .env (ver README)');
    return correos;
  } catch (error) {
    console.error('Correos de Surca apagados:', (error as Error).name);
    return undefined;
  }
}

// La traducción al inglés necesita el modelo en modelos/ y el cambio 011 en la base.
async function traduccionAlIngles() {
  try {
    const { rows } = await pool.query(
      "SELECT 1 FROM information_schema.columns WHERE table_name = 'locales' AND column_name = 'historia_en'",
    );
    if (!rows.length) {
      console.log('Traducción apagada: falta aplicar db/011_traducciones.sql');
      return undefined;
    }
    const traductor = await crearTraductor();
    if (!traductor) {
      console.log('Traducción apagada: falta el modelo (pnpm modelo:traductor)');
      return undefined;
    }
    console.log('Traducción al inglés encendida');
    const traducir = crearTraduccionDelCatalogo(pool, traductor);
    void traducir();
    setInterval(() => void traducir(), 10 * 60_000).unref();
    return traducir;
  } catch (error) {
    console.error('Traducción apagada:', (error as Error).name);
    return undefined;
  }
}

crearApp({
  alGuardarTextos: await traduccionAlIngles(),
  correos: correosDeSurca(),
  proxies: env.TRUST_PROXY,
  origenes: env.CORS_ORIGENES,
  pool,
  verificar: crearVerificador(env.FIREBASE_PROJECT_ID),
  revisarFoto: await revisionDeFotos(),
}).listen(env.PORT, () => {
  console.log(`API de Surca escuchando en http://localhost:${env.PORT}/api`);
});
