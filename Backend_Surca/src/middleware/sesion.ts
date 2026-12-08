import type { Request, RequestHandler } from 'express';
import type { Pool } from 'pg';
import type { Sesion, VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';

export type Rol = 'productor' | 'comprador' | 'admin';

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
      throw new ErrorApi(401, 'Tu sesión venció. Vuelve a iniciar sesión.');
    }
    if (!sesion.correoVerificado && !sinVerificar) throw new ErrorApi(403, 'Verifica tu correo para continuar.');
    req.sesion = sesion;
    next();
  };
}

/** Busca el perfil de quien inició sesión. El rol sale de la base, nunca de la app. */
export function requierePerfil(pool: Pool, rol?: Rol): RequestHandler {
  return async (req, _res, next) => {
    const { rows } = await pool.query<Usuario & { activo: boolean }>(
      'SELECT id, nombre, correo, rol, telefono, sector, activo FROM usuarios WHERE firebase_uid = $1',
      [req.sesion!.uid],
    );
    const usuario = rows[0];
    if (!usuario) throw new ErrorApi(404, 'Todavía no has creado tu perfil.');
    if (!usuario.activo) throw new ErrorApi(403, 'Tu cuenta está desactivada.');
    if (rol && usuario.rol !== rol) {
      throw new ErrorApi(403, `Esta opción es solo para cuentas de ${rol}.`);
    }
    req.usuario = usuario;
    req.usuarioId = usuario.id;
    next();
  };
}

/** El usuario que dejó requierePerfil. */
export const usuarioDe = (req: Request) => req.usuario!;
