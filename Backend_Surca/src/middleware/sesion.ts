import type { Request, RequestHandler } from 'express';
import type { Pool } from 'pg';
import type { Sesion, VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';

export type Rol = 'productor' | 'comprador' | 'repartidor' | 'admin' | 'superadmin';

export interface Usuario {
  id: string;
  nombre: string;
  correo: string;
  rol: Rol;
  telefono: string;
  sector: string;
}

declare global {
  namespace Express {
    interface Request {
      sesion?: Sesion;
      usuario?: Usuario;
      usuarioId?: string;
    }
  }
}

/** Exige un token de Firebase válido y, salvo que se indique, un correo ya verificado. */
export function requiereSesion(verificar: VerificarToken, { sinVerificar = false } = {}): RequestHandler {
  return async (req, _res, next) => {
    const [tipo, token] = (req.header('authorization') ?? '').split(' ');
    if (tipo !== 'Bearer' || !token) throw new ErrorApi(401, 'Inicia sesión para continuar.');
    let sesion: Sesion;
    try {
      sesion = await verificar(token);
    } catch {
      throw new ErrorApi(401, VENCIDA);
    }
    if (!sesion.correoVerificado && !sinVerificar) throw new ErrorApi(403, 'Verifica tu correo para continuar.');
    req.sesion = sesion;
    next();
  };
}

/** Tiempo sin usar la app tras el que hay que volver a ingresar. */
export const INACTIVIDAD_MS = 60 * 60 * 1000;

const VENCIDA = 'Tu sesión venció. Vuelve a iniciar sesión.';

/**
 * Una sesión deja de servir si se cerró después de ese ingreso, o si pasó más
 * de una hora sin uso y no se volvió a ingresar. Renovar el token no basta:
 * conserva la hora del ingreso.
 */
export function sesionVencida(
  ingresadoEn: number,
  ultimaActividad: Date | null,
  cerradaEn: Date | null,
  ahora = Date.now(),
): boolean {
  // El token guarda el ingreso en segundos enteros.
  if (cerradaEn && ingresadoEn < Math.floor(cerradaEn.getTime() / 1000)) return true;
  if (!ultimaActividad || ahora - ultimaActividad.getTime() <= INACTIVIDAD_MS) return false;
  return ingresadoEn * 1000 <= ultimaActividad.getTime();
}

/** Busca el perfil de quien inició sesión. El rol sale de la base, nunca de la app. */
export function requierePerfil(pool: Pool, rol?: Rol): RequestHandler {
  return async (req, _res, next) => {
    type Fila = Usuario & { activo: boolean; ultima_actividad: Date | null; sesion_cerrada_en: Date | null };
    const { rows } = await pool.query<Fila>(
      `SELECT id, nombre, correo, rol, telefono, sector, activo, ultima_actividad, sesion_cerrada_en
         FROM usuarios WHERE firebase_uid = $1`,
      [req.sesion!.uid],
    );
    const usuario = rows[0];
    if (!usuario) throw new ErrorApi(404, 'Todavía no has creado tu perfil.');
    if (!usuario.activo) throw new ErrorApi(403, 'Tu cuenta está desactivada.');
    // El superadministrador también puede todo lo del administrador.
    if (rol && usuario.rol !== rol && !(rol === 'admin' && usuario.rol === 'superadmin')) {
      throw new ErrorApi(403, `Esta opción es solo para cuentas de ${rol}.`);
    }
    const { ingresadoEn } = req.sesion!;
    if (ingresadoEn !== undefined) {
      if (sesionVencida(ingresadoEn, usuario.ultima_actividad, usuario.sesion_cerrada_en)) {
        throw new ErrorApi(401, VENCIDA);
      }
      // Se anota como mucho una vez por minuto, para no escribir en cada petición.
      if (!usuario.ultima_actividad || Date.now() - usuario.ultima_actividad.getTime() > 60_000) {
        await pool.query('UPDATE usuarios SET ultima_actividad = now() WHERE id = $1', [usuario.id]);
      }
    }
    req.usuario = usuario;
    req.usuarioId = usuario.id;
    next();
  };
}

/** El usuario que dejó requierePerfil. */
export const usuarioDe = (req: Request) => req.usuario!;
