import pg from 'pg';
import { env } from '../config/env.js';

// Un solo pool de conexiones para toda la API.
// En la nube la dirección debe terminar en ?sslmode=require para cifrar la conexión.
export const pool = new pg.Pool({
  connectionString: env.DATABASE_URL,
  max: 10,
});
