import { Router } from 'express';
import type { Pool } from 'pg';
import { z } from 'zod';
import type { VerificarToken } from '../auth/firebase.js';
import { ErrorApi } from '../errores.js';
import { limiteEstricto } from '../middleware/limites.js';
import { requierePerfil, requiereSesion, usuarioDe } from '../middleware/sesion.js';
import { sinCambio015 } from './entregas.js';
import { cambiarEstado, columnaProductor, crearPedido, type Pedido } from '../services/pedidos.js';

const nuevoPedido = z.object({
  producto_id: z.string().max(36),
  cantidad: z.number().int().min(1).max(1_000_000),
  precio_unitario_centavos: z.number().int().min(1),
  clave_idempotencia: z.string().min(8).max(100),
});

const nuevoEstado = z.object({ estado: z.enum(['confirmado', 'rechazado', 'entregado']) });

// La foto es la del producto; en la otra presentación, la del principal.
const IMAGEN = `COALESCE((SELECT COALESCE('/fotos/' || x.foto_id, x.imagen_clave)
  FROM productos y JOIN productos x ON x.id = COALESCE(y.presentacion_de, y.id)
 WHERE y.id = p.producto_id), '')`;
const COLUMNAS = `p.id, p.producto_id, p.nombre_producto AS producto, ${IMAGEN} AS imagen, p.unidad,
  p.cantidad, p.precio_unitario_centavos, p.total_centavos, p.estado, p.creado_en,
  ${columnaProductor('p')}`;

const conImagen = (pedido: Pedido) => ({ ...pedido, imagen: '' });

export function pedidosRouter(pool: Pool, verificar: VerificarToken) {
  const router = Router();
  const sesion = requiereSesion(verificar);
  const comprador = requierePerfil(pool, 'comprador');
  const productor = requierePerfil(pool, 'productor');
  // El carrito manda un pedido por producto, todos a la vez.
  const frenoPedidos = limiteEstricto(40);
  const frenoEstados = limiteEstricto(30);

  const loLlevaUnRepartidor = async (pedidoId: string, productorId: string) => {
    try {
      const { rowCount } = await pool.query(
        `SELECT 1 FROM pedidos p JOIN productos pr ON pr.id = p.producto_id
          WHERE p.id::text = $1 AND pr.productor_id = $2
            AND p.repartidor_id IS NOT NULL AND p.estado = 'confirmado'`,
        [pedidoId, productorId],
      );
      return Boolean(rowCount);
    } catch (error) {
      if (!sinCambio015(error)) throw error;
      return false;
    }
  };

  // Quien compra sale de la sesión. Repetir la misma clave devuelve el pedido ya guardado.
  router.post('/pedidos', sesion, comprador, frenoPedidos, async (req, res) => {
    const datos = nuevoPedido.parse(req.body);
    const { pedido, repetido } = await crearPedido(pool, {
      compradorId: usuarioDe(req).id,
      productoId: datos.producto_id,
      cantidad: datos.cantidad,
      precioVistoCentavos: datos.precio_unitario_centavos,
      claveIdempotencia: datos.clave_idempotencia,
    });
    res.status(repetido ? 200 : 201).json(conImagen(pedido));
  });

  router.get('/pedidos', sesion, comprador, async (req, res) => {
    const { rows } = await pool.query(
      `SELECT ${COLUMNAS} FROM pedidos p
        WHERE p.comprador_id = $1 ORDER BY p.creado_en DESC LIMIT 500`,
      [usuarioDe(req).id],
    );
    res.json(rows);
  });

  // Al productor solo se le da el nombre de quien compra, no su correo.
  router.get('/pedidos/recibidos', sesion, productor, async (req, res) => {
    const { rows } = await pool.query(
      `SELECT ${COLUMNAS}, u.nombre AS comprador
         FROM pedidos p
         JOIN productos pr ON pr.id = p.producto_id
         JOIN usuarios u ON u.id = p.comprador_id
        WHERE pr.productor_id = $1 ORDER BY p.creado_en DESC LIMIT 500`,
      [usuarioDe(req).id],
    );
    res.json(rows);
  });

  router.patch('/pedidos/:id/estado', sesion, productor, frenoEstados, async (req, res) => {
    const { estado } = nuevoEstado.parse(req.body);
    // Si ya lo tomó un repartidor, la entrega la confirma él.
    if (estado === 'entregado' && (await loLlevaUnRepartidor(String(req.params.id), usuarioDe(req).id))) {
      throw new ErrorApi(409, 'Este pedido lo lleva un repartidor; él confirma la entrega.');
    }
    const pedido = await cambiarEstado(pool, {
      pedidoId: String(req.params.id),
      productorId: usuarioDe(req).id,
      estado,
    });
    res.json(conImagen(pedido));
  });

  return router;
}
