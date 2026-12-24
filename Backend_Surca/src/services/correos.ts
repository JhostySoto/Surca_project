import { readFileSync } from 'node:fs';
import { cert, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import nodemailer from 'nodemailer';
import { correoRecuperacion, correoVerificacion, type Correo } from './plantillas_correo.js';

/** Lo que las rutas necesitan para mandar los correos de la cuenta. */
export interface CorreosDeCuenta {
  verificacion(correo: string): Promise<void>;
  /** Si no existe una cuenta con ese correo no hace nada, y tampoco avisa. */
  recuperacion(correo: string): Promise<void>;
}

export interface AjustesCorreo {
  SMTP_HOST?: string;
  SMTP_PUERTO: number;
  SMTP_USUARIO?: string;
  SMTP_CLAVE?: string;
  CORREO_REMITENTE?: string;
  /** Ruta del archivo de la cuenta de servicio de Firebase. Es secreto. */
  FIREBASE_CREDENCIALES?: string;
}

const SIN_CUENTA = new Set(['auth/user-not-found', 'auth/email-not-found']);

/** Devuelve undefined si falta algún dato: la app usa entonces los correos de Firebase. */
export function crearCorreos(ajustes: AjustesCorreo): CorreosDeCuenta | undefined {
  const { SMTP_HOST, SMTP_PUERTO, SMTP_USUARIO, SMTP_CLAVE, FIREBASE_CREDENCIALES } = ajustes;
  if (!SMTP_HOST || !SMTP_USUARIO || !SMTP_CLAVE || !FIREBASE_CREDENCIALES) return undefined;

  const app = initializeApp({ credential: cert(JSON.parse(readFileSync(FIREBASE_CREDENCIALES, 'utf8'))) }, 'correos');
  const auth = getAuth(app);
  const transporte = nodemailer.createTransport({
    host: SMTP_HOST,
    port: SMTP_PUERTO,
    // El 465 cifra desde el inicio; el 587 cifra al conectar y aquí se exige.
    secure: SMTP_PUERTO === 465,
    requireTLS: SMTP_PUERTO !== 465,
    auth: { user: SMTP_USUARIO, pass: SMTP_CLAVE },
    connectionTimeout: 8_000,
    socketTimeout: 10_000,
  });
  const logo = new URL('../../recursos/logo_correo.png', import.meta.url);

  const enviar = async (para: string, mensaje: Correo) => {
    await transporte.sendMail({
      from: { name: 'Surca', address: ajustes.CORREO_REMITENTE || SMTP_USUARIO },
      to: para,
      subject: mensaje.asunto,
      html: mensaje.html,
      text: mensaje.texto,
      attachments: [{ filename: 'surca.png', content: readFileSync(logo), cid: 'logo-surca' }],
    });
  };

  return {
    async verificacion(correo) {
      const usuario = await auth.getUserByEmail(correo);
      const enlace = await auth.generateEmailVerificationLink(correo);
      await enviar(correo, correoVerificacion(enlace, usuario.displayName));
    },
    async recuperacion(correo) {
      let enlace: string;
      try {
        enlace = await auth.generatePasswordResetLink(correo);
      } catch (error) {
        if (SIN_CUENTA.has((error as { code?: string }).code ?? '')) return;
        throw error;
      }
      await enviar(correo, correoRecuperacion(enlace));
    },
  };
}
