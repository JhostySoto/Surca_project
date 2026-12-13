import jwt from 'jsonwebtoken';

// Verifica el ID token de Firebase Authentication con las claves públicas de Google.
// No hace falta ninguna clave secreta: basta con el identificador del proyecto.
// https://firebase.google.com/docs/auth/admin/verify-id-tokens

export interface Sesion {
  uid: string;
  correo: string;
  correoVerificado: boolean;
  /** Cuándo escribió sus credenciales (segundos). No cambia al renovar el token. */
  ingresadoEn?: number;
}

export type VerificarToken = (token: string) => Promise<Sesion>;

/** Certificados públicos por identificador de clave (kid). */
export type ObtenerClaves = () => Promise<Record<string, string>>;

const CERTIFICADOS =
  'https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com';

/** Descarga los certificados de Google y los guarda el tiempo que Google indica. */
function clavesDeGoogle(): ObtenerClaves {
  let guardadas: Record<string, string> = {};
  let vencen = 0;
  return async () => {
    if (Date.now() < vencen) return guardadas;
    const respuesta = await fetch(CERTIFICADOS, { signal: AbortSignal.timeout(10_000) });
    if (!respuesta.ok) throw new Error(`No se pudieron leer las claves de Google (${respuesta.status})`);
    guardadas = (await respuesta.json()) as Record<string, string>;
    const segundos = Number(/max-age=(\d+)/.exec(respuesta.headers.get('cache-control') ?? '')?.[1] ?? 3600);
    vencen = Date.now() + segundos * 1000;
    return guardadas;
  };
}

export function crearVerificador(proyecto: string, obtenerClaves = clavesDeGoogle()): VerificarToken {
  return async (token) => {
    const kid = jwt.decode(token, { complete: true })?.header.kid;
    const claves = await obtenerClaves();
    const certificado = kid && Object.hasOwn(claves, kid) ? claves[kid] : undefined;
    if (!certificado) throw new Error('Clave desconocida');

    const datos = jwt.verify(token, certificado, {
      algorithms: ['RS256'],
      audience: proyecto,
      issuer: `https://securetoken.google.com/${proyecto}`,
    }) as jwt.JwtPayload;

    // jsonwebtoken acepta un token sin vencimiento: aquí se exige.
    if (!datos.sub || typeof datos.exp !== 'number' || typeof datos.email !== 'string') {
      throw new Error('Token incompleto');
    }
    return {
      uid: datos.sub,
      correo: datos.email,
      correoVerificado: datos.email_verified === true,
      ...(typeof datos.auth_time === 'number' ? { ingresadoEn: datos.auth_time } : {}),
    };
  };
}
