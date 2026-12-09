import 'dotenv/config';
import { z } from 'zod';

// Validamos las variables de entorno al arrancar para fallar rápido y con un mensaje claro.
const esquema = z.object({
  PORT: z.coerce.number().default(3000),
  // Número de proxies delante de la API; 0 si corre sin proxy.
  TRUST_PROXY: z.coerce.number().int().min(0).default(0),
  // Identificador del proyecto de Firebase (no es secreto).
  FIREBASE_PROJECT_ID: z.string().min(1, 'Falta FIREBASE_PROJECT_ID'),
  DATABASE_URL: z.string().min(1, 'Falta DATABASE_URL'),
  JWT_SECRET: z.string().min(16, 'JWT_SECRET debe tener al menos 16 caracteres'),
});

export const env = esquema.parse(process.env);
