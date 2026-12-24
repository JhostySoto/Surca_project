// Guarda en muestras/ cómo se ven los correos, sin enviar nada.
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { correoRecuperacion, correoVerificacion } from './plantillas_correo.js';

const logo = `data:image/png;base64,${(await readFile('recursos/logo_correo.png')).toString('base64')}`;
// Enlace de ejemplo: no abre ninguna cuenta.
const enlace = 'https://ejemplo.surca.test/accion?codigo=EJEMPLO';

await mkdir('muestras', { recursive: true });
await writeFile('muestras/verificacion.html', correoVerificacion(enlace, 'María (ejemplo)', logo).html);
await writeFile('muestras/recuperacion.html', correoRecuperacion(enlace, 'María (ejemplo)', logo).html);
console.log('Listo: muestras/verificacion.html y muestras/recuperacion.html');
