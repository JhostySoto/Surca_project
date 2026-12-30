// Guarda en muestras/ cómo se ven los correos, sin enviar nada.
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { correoRecuperacion, correoVerificacion, type Correo } from './plantillas_correo.js';

// En el navegador no hay adjuntos: los dibujos se meten dentro del archivo.
async function conDibujos({ html, imagenes }: Correo) {
  for (const nombre of imagenes) {
    const datos = (await readFile(`recursos/${nombre}.png`)).toString('base64');
    html = html.replaceAll(`cid:${nombre}`, `data:image/png;base64,${datos}`);
  }
  return html;
}

// Enlace de ejemplo: no abre ninguna cuenta.
const enlace = 'https://ejemplo.surca.test/accion?codigo=EJEMPLO';

await mkdir('muestras', { recursive: true });
await writeFile('muestras/verificacion.html', await conDibujos(correoVerificacion(enlace, '[nombre del usuario]')));
await writeFile('muestras/recuperacion.html', await conDibujos(correoRecuperacion(enlace, '[nombre del usuario]')));
console.log('Listo: muestras/verificacion.html y muestras/recuperacion.html');
