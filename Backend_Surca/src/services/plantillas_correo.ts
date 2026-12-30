// El diseño de los correos de Surca. Van con tablas y estilos en línea porque
// así los entienden Gmail, Outlook y los demás. El sello está en recursos/ y va
// adjunto: cada «cid:nombre» del HTML es el archivo recursos/nombre.png.

export interface Correo {
  asunto: string;
  html: string;
  /** La misma información sin diseño, para quien no ve el HTML. */
  texto: string;
  /** Nombres de los dibujos de recursos/ que hay que adjuntar. */
  imagenes: string[];
}

interface Contenido {
  asunto: string;
  titulo: string;
  parrafos: string[];
  boton: string;
  nota: string;
}

// Solo datos que Surca tiene de verdad: un dato por línea.
const PIE = ['Del surco a tu mesa, en Loja', 'Proyecto integrador de la UIDE Sede Loja'];

const escapar = (texto: string) =>
  texto.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

const serifa = "font-family:'EB Garamond',Garamond,Georgia,'Noto Serif',serif";
const letra = "font-family:'Segoe UI',Roboto,Helvetica,Arial,sans-serif";

const parrafo = (texto: string, extra = '') =>
  `<p style="${letra};margin:0 0 12px;font-size:15px;line-height:1.55;color:#24211c;text-align:justify;-webkit-hyphens:auto;hyphens:auto;${extra}">${escapar(texto)}</p>`;

function armar(c: Contenido, saludo: string, enlace: string): Correo {
  const url = escapar(enlace);
  const html = `<!doctype html>
<html lang="es-EC">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light">
<title>${escapar(c.asunto)}</title>
</head>
<body style="margin:0;padding:0;background:#f6f3ea;">
<div style="display:none;max-height:0;overflow:hidden;">${escapar(c.parrafos[0]!)}</div>
<table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background:#f6f3ea;">
<tr><td align="center" style="padding:28px 12px;">
<table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="max-width:560px;background:#ffffff;border-radius:16px;overflow:hidden;border:1px solid #d8d3bd;">
  <tr><td align="center" style="background:#f7f4ea;border-bottom:3px solid #d0ad55;padding:18px 20px;">
    <img src="cid:sello" width="96" height="96" alt="Surca · Del surco a tu mesa" style="display:block;">
  </td></tr>
  <tr><td style="padding:20px 34px 24px;">
    <h1 style="${serifa};margin:0 0 18px;font-size:28px;line-height:1.25;color:#1c4228;text-align:center;">${escapar(c.titulo)}</h1>
    ${[saludo, ...c.parrafos].map((t) => parrafo(t)).join('\n    ')}
    <p style="margin:6px 0 20px;text-align:center;"><a href="${url}" style="${letra};display:inline-block;background:#1c3b22;color:#ffffff;text-decoration:none;font-size:15px;font-weight:bold;padding:12px 24px;border-radius:30px;border:2px solid #c4a24c;">${escapar(c.boton)} →</a></p>
    <table role="presentation" width="100%" cellspacing="0" cellpadding="0"><tr><td style="background:#faf8f1;border:1px solid #e2dcc6;border-radius:10px;padding:14px 16px;">
      <p style="${letra};margin:0;font-size:13px;line-height:1.6;color:#3a352c;">Si el botón no funciona, puedes usar este enlace directo:<br><a href="${url}" style="color:#7a5a20;word-break:break-all;">${url}</a></p>
    </td></tr></table>
    ${parrafo(c.nota, 'margin:14px 0 22px;font-size:13px;')}
    <div style="border-top:1px solid #ddd8c8;padding-top:14px;text-align:center;">
      <p style="${serifa};margin:0 0 4px;font-size:17px;font-weight:bold;color:#1c4228;">Surca</p>
      ${PIE.map((l) => `<p style="${letra};margin:0;font-size:12px;line-height:1.9;color:#6b6a5c;">${l}</p>`).join('\n      ')}
    </div>
  </td></tr>
</table>
</td></tr>
</table>
</body>
</html>`;
  const texto = [c.titulo, '', saludo, ...c.parrafos, '', `${c.boton}: ${enlace}`, '', c.nota, '', 'Surca', ...PIE].join('\n');
  return { asunto: c.asunto, html, texto, imagenes: ['sello'] };
}

const saludoA = (nombre?: string) => (nombre?.trim() ? `Hola, ${nombre.trim()}:` : 'Hola:');

export function correoVerificacion(enlace: string, nombre?: string): Correo {
  return armar(
    {
      asunto: 'Activa tu cuenta de Surca',
      titulo: 'Confirma tu cuenta en Surca',
      parrafos: [
        'Gracias por registrarte en Surca. Estamos listos para ayudarte a conectar con los productores locales de Loja y acceder a alimentos frescos del campo.',
        'Por favor, confirma tu correo electrónico para activar tu cuenta:',
      ],
      boton: 'Activar mi cuenta',
      nota: 'Si no creaste una cuenta en Surca, puedes ignorar este mensaje.',
    },
    saludoA(nombre),
    enlace,
  );
}

export function correoRecuperacion(enlace: string, nombre?: string): Correo {
  return armar(
    {
      asunto: 'Cambia tu contraseña de Surca',
      titulo: 'Restablecer contraseña',
      parrafos: [
        'Hemos recibido una solicitud para cambiar la contraseña de tu cuenta Surca. Para establecer una nueva contraseña de acceso, haz clic en el botón a continuación:',
      ],
      boton: 'Cambiar mi contraseña',
      nota: 'Si no solicitaste este cambio, puedes ignorar este correo con tranquilidad. Tu contraseña actual no se modificará.',
    },
    saludoA(nombre),
    enlace,
  );
}
