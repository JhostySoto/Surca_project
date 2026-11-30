import mysql from 'mysql2/promise';
import { env } from '../config/env.js';

// Un solo pool de conexiones para toda la API.
export const pool = mysql.createPool({
  uri: env.DATABASE_URL,
  waitForConnections: true,
  connectionLimit: 10,
  // Los DECIMAL llegan como texto para no perder precisión.
  decimalNumbers: false,
});
