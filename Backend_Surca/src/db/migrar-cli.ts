// Uso: pnpm db:migrar local   |   pnpm db:migrar supabase
// La contraseña de administración se pide cada vez y no se guarda.
import pg from 'pg';
import { abrirConsola, confirma, destino } from './consola.js';
import { migrar, revisar } from './migrar.js';

async function principal() {
  const cual = process.argv[2];
  if (cual !== 'local' && cual !== 'supabase') {
    console.log('Indique la base:\n  pnpm db:migrar local\n  pnpm db:migrar supabase');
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
      const { porAnotar, pendientes } = await revisar(base);
      if (porAnotar.length) console.log(`Ya estaban, solo se anotan: ${porAnotar.join(', ')}`);
      if (!pendientes.length && !porAnotar.length) {
        console.log('La base está al día. No hay nada que aplicar.');
        return;
      }
      if (pendientes.length) console.log(`Se van a aplicar: ${pendientes.join(', ')}`);
      if (!confirma(await consola.preguntar('Escriba si para continuar: '))) {
        console.log('Cancelado. No se cambió nada.');
        return;
      }
      const aplicados = await migrar(base);
      console.log(`Listo. Cambios aplicados: ${aplicados.length}.`);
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
