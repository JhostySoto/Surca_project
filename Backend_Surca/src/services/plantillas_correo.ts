// El diseño de los correos de Surca. Van con tablas y estilos en línea porque
// así los entienden Gmail, Outlook y los demás.

export interface Correo {
  asunto: string;
  html: string;
  /** La misma información sin diseño, para quien no ve el HTML. */
  texto: string;
}

interface Contenido {
  asunto: string;
  titulo: string;
  saludo: string;
  explicacion: string;
  boton: string;
  nota: string;
}

/** El logo va adjunto al correo con este identificador. */
export const LOGO_ADJUNTO = 'cid:logo-surca';

const escapar = (texto: string) =>
  texto.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

function armar(c: Contenido, enlace: string, logo: string): Correo {
  const url = escapar(enlace);
  const serifa = "font-family:Georgia,'Noto Serif','Times New Roman',serif";
  const letra = "font-family:'Segoe UI',Roboto,Helvetica,Arial,sans-serif";
  const html = `<!doctype html>
<html lang="es-EC">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light">
<title>${escapar(c.asunto)}</title>
</head>
<body style="margin:0;padding:0;background:#f6f0e4;">
<div style="display:none;max-height:0;overflow:hidden;">${escapar(c.explicacion)}</div>
<table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background:#f6f0e4;">
<tr><td align="center" style="padding:32px 14px;">
<table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="max-width:520px;background:#ffffff;border-radius:18px;overflow:hidden;border:1px solid #e6d9b8;">
  <tr><td align="center" style="background:#14391f;padding:26px 20px 22px;">
    <img src="${logo}" width="76" height="76" alt="" style="display:block;border-radius:50%;background:#f6f0e4;padding:6px;">
    <div style="${serifa};font-size:24px;font-weight:bold;color:#ffffff;padding-top:10px;">Surca</div>
    <div style="${letra};font-size:13px;color:#cfe0c6;padding-top:2px;">Del surco a tu mesa, en Loja</div>
  </td></tr>
  <tr><td style="height:4px;background:#d9b866;font-size:0;line-height:0;">&nbsp;</td></tr>
  <tr><td style="padding:32px 34px 8px;">
    <h1 style="${serifa};margin:0 0 18px;font-size:24px;line-height:1.25;color:#1f4d2e;">${escapar(c.titulo)}</h1>
    <p style="${letra};margin:0 0 10px;font-size:16px;line-height:1.6;color:#2f2a24;">${escapar(c.saludo)}</p>
    <p style="${letra};margin:0;font-size:16px;line-height:1.6;color:#2f2a24;">${escapar(c.explicacion)}</p>
  </td></tr>
  <tr><td align="center" style="padding:24px 34px;">
    <a href="${url}" style="${letra};display:inline-block;background:#1f4d2e;color:#ffffff;text-decoration:none;font-size:16px;font-weight:bold;padding:14px 34px;border-radius:10px;">${escapar(c.boton)}</a>
  </td></tr>
  <tr><td style="padding:0 34px 26px;">
    <p style="${letra};margin:0 0 14px;font-size:13px;line-height:1.6;color:#6b6258;">Si el botón no funciona, copia esta dirección en tu navegador:<br><a href="${url}" style="color:#7a5230;word-break:break-all;">${url}</a></p>
    <p style="${letra};margin:0;padding-top:14px;border-top:1px dashed #d9b866;font-size:13px;line-height:1.6;color:#6b6258;">${escapar(c.nota)}</p>
  </td></tr>
  <tr><td align="center" style="background:#eef3ea;padding:16px 24px;">
    <div style="${letra};font-size:12px;line-height:1.6;color:#4d5b47;">Surca · Loja, Ecuador<br>Proyecto integrador de la UIDE Loja</div>
  </td></tr>
</table>
</td></tr>
</table>
</body>
</html>`;
  const texto = [c.titulo, '', c.saludo, c.explicacion, '', `${c.boton}: ${enlace}`, '', c.nota, '', 'Surca · Loja, Ecuador'].join('\n');
  return { asunto: c.asunto, html, texto };
}

const saludoA = (nombre?: string) => (nombre?.trim() ? `Hola, ${nombre.trim()}:` : 'Hola:');

export function correoVerificacion(enlace: string, nombre?: string, logo = LOGO_ADJUNTO): Correo {
  return armar(
    {
      asunto: 'Activa tu cuenta de Surca',
      titulo: 'Confirma que este correo es tuyo',
      saludo: saludoA(nombre),
      explicacion: 'Gracias por crear tu cuenta en Surca. Para activarla, confirma tu correo con el siguiente botón.',
      boton: 'Activar mi cuenta',
      nota: 'Si no creaste una cuenta en Surca, puedes ignorar este mensaje.',
    },
    enlace,
    logo,
  );
}

export function correoRecuperacion(enlace: string, nombre?: string, logo = LOGO_ADJUNTO): Correo {
  return armar(
    {
      asunto: 'Cambia tu contraseña de Surca',
      titulo: 'Crea una contraseña nueva',
      saludo: saludoA(nombre),
      explicacion: 'Recibimos una solicitud para cambiar la contraseña de tu cuenta. Puedes crear una nueva con el siguiente botón.',
      boton: 'Cambiar mi contraseña',
      nota: 'Si no pediste este cambio, ignora el mensaje: tu contraseña sigue igual.',
    },
    enlace,
    logo,
  );
}
