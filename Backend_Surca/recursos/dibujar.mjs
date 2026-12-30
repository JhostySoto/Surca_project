// Sello de los correos: el logo con el nombre y el lema alrededor.
// Se genera una vez con: pnpm correos:dibujos
// Va como PNG porque Gmail y Outlook no muestran SVG.
import { fileURLToPath } from 'node:url';
import sharp from 'sharp';

const ruta = (nombre) => fileURLToPath(new URL(nombre, import.meta.url));
const serifa = "Garamond, Georgia, 'Noto Serif', serif";

// La librería que convierte a PNG no sabe escribir en curva: se pone letra por letra.
function curva(texto, radio, centro, paso, tamano, abajo = false) {
  const inicio = centro - (paso * (texto.length - 1)) / 2 * (abajo ? -1 : 1);
  return [...texto].map((letra, i) => {
    const angulo = inicio + paso * i * (abajo ? -1 : 1);
    const rad = (angulo * Math.PI) / 180;
    const x = 150 + radio * Math.sin(rad);
    const y = 150 - radio * Math.cos(rad);
    const giro = abajo ? angulo - 180 : angulo;
    return `<text transform="translate(${x.toFixed(1)} ${y.toFixed(1)}) rotate(${giro.toFixed(1)})" font-size="${tamano}">${letra.trim()}</text>`;
  }).join('');
}

const anillo = `<svg xmlns="http://www.w3.org/2000/svg" width="300" height="300">
  <circle cx="150" cy="150" r="146" fill="#fbf8ee" stroke="#1f4d2e" stroke-width="4"/>
  <circle cx="150" cy="150" r="102" fill="none" stroke="#8db580" stroke-width="2"/>
  <g font-family="${serifa}" font-weight="bold" fill="#1f4d2e" text-anchor="middle">
    ${curva('SURCA', 113, 0, 17, 36)}
    ${curva('DEL SURCO A TU MESA', 131, 180, 8, 21, true)}
  </g>
  <circle cx="30" cy="150" r="4" fill="#d9b866"/><circle cx="270" cy="150" r="4" fill="#d9b866"/>
</svg>`;

const logo = await sharp(ruta('../../hosting/logo_surca.png'))
  .resize(164, 164, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
  .toBuffer();
await sharp(Buffer.from(anillo)).composite([{ input: logo, left: 68, top: 68 }]).png({ palette: true }).toFile(ruta('sello.png'));
console.log('Sello listo en recursos/sello.png');
