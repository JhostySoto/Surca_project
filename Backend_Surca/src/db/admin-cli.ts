// Uso: pnpm db:admin local|supabase correo@ejemplo.com [--super]
import pg from 'pg';
import { darAdministrador } from './admin.js';
import { abrirConsola, confirma, destino } from './consola.js';

async function principal() {
  const [cual, correo, marca] = process.argv.slice(2);
  const rol = marca === '--super' ? 'superadmin' : 'admin';
  const nombreRol = rol === 'superadmin' ? 'superadministrador' : 'administrador';
  if ((cual !== 'local' && cual !== 'supabase') || !correo?.includes('@')) {
    console.log('Uso:\n  pnpm db:admin local correo@ejemplo.com\n  pnpm db:admin supabase correo@ejemplo.com\n  Agregue --super para el superadministrador.');
    process.exitCode = 1;
    return;
  }
  const config = destino(cual);
  const consola = abrirConsola();
  try {
    console.log(`Base: ${cual.toUpperCase()} (${config.host}, ${config.database})`);
    const password = await consola.preguntar(`Contraseña de ${config.user}: `, true);
    const base = new pg.Client({ ...config, password });
    await base.connect();
    try {
      const pregunta = `Escriba si para dar permisos de ${nombreRol} a ${correo}: `;
      if (!confirma(await consola.preguntar(pregunta))) {
        console.log('Cancelado. No se cambió nada.');
        return;
      }
      console.log(`Listo: ${await darAdministrador(base, correo, rol)} es ${nombreRol}.`);
    } finally {
      await base.end();
    }
  } finally {
    consola.cerrar();
  }
}

principal().catch((error: Error) => {
  console.error(`No se pudo: ${error.message}`);
  process.exitCode = 1;
});
