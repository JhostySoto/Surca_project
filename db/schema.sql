-- Esquema inicial de Surca (MySQL 8).
-- Se ejecuta solo la primera vez que se crea el contenedor (ver docker-compose.yml).

SET NAMES utf8mb4;

CREATE TABLE usuarios (
  id             CHAR(36)      NOT NULL DEFAULT (UUID()),
  nombre         VARCHAR(120)  NOT NULL,
  correo         VARCHAR(255)  NOT NULL,
  password_hash  VARCHAR(255)  NOT NULL,
  rol            ENUM('productor', 'comprador') NOT NULL,
  creado_en      DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  UNIQUE KEY uq_usuarios_correo (correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE productos (
  id                    CHAR(36)     NOT NULL DEFAULT (UUID()),
  productor_id          CHAR(36)     NOT NULL,
  nombre                VARCHAR(120) NOT NULL,
  categoria             ENUM('hortalizas', 'tuberculos', 'cereales', 'frutas', 'lacteos', 'otros') NOT NULL,
  precio_centavos       INT          NOT NULL, -- dólares en centavos
  unidad                VARCHAR(40)  NOT NULL, -- libra, mazorca, etc.
  cantidad_disponible   INT          NOT NULL,
  activo                BOOLEAN      NOT NULL DEFAULT TRUE,
  creado_en             DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  KEY idx_productos_categoria (categoria, activo),
  CONSTRAINT ck_productos_precio CHECK (precio_centavos > 0),
  CONSTRAINT ck_productos_cantidad CHECK (cantidad_disponible >= 0),
  CONSTRAINT fk_productos_productor FOREIGN KEY (productor_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE pedidos (
  id                    CHAR(36)     NOT NULL DEFAULT (UUID()),
  comprador_id          CHAR(36)     NOT NULL,
  producto_id           CHAR(36)     NOT NULL,
  cantidad              INT          NOT NULL,
  total_centavos        INT          NOT NULL,
  estado                ENUM('enviado', 'confirmado', 'entregado') NOT NULL DEFAULT 'enviado',
  -- La app manda una clave única por pedido. Si la repite, el servidor no crea un segundo pedido
  -- (el índice único falla con ER_DUP_ENTRY y la API devuelve el pedido ya guardado).
  clave_idempotencia    VARCHAR(100) NOT NULL,
  creado_en             DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  UNIQUE KEY uq_pedidos_idempotencia (comprador_id, clave_idempotencia),
  CONSTRAINT ck_pedidos_cantidad CHECK (cantidad > 0),
  CONSTRAINT ck_pedidos_total CHECK (total_centavos > 0),
  CONSTRAINT fk_pedidos_comprador FOREIGN KEY (comprador_id) REFERENCES usuarios (id),
  CONSTRAINT fk_pedidos_producto FOREIGN KEY (producto_id) REFERENCES productos (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- La escribe el script de AI_Surca una vez al día. La API solo la lee.
CREATE TABLE estimaciones (
  id                  CHAR(36)      NOT NULL DEFAULT (UUID()),
  producto_id         CHAR(36)      NOT NULL,
  semana_inicio       DATE          NOT NULL,
  cantidad_estimada   DECIMAL(10,2) NOT NULL,
  es_simulado         BOOLEAN       NOT NULL DEFAULT TRUE, -- los datos de entrenamiento son simulados
  generado_en         DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  UNIQUE KEY uq_estimaciones_producto_semana (producto_id, semana_inicio),
  CONSTRAINT fk_estimaciones_producto FOREIGN KEY (producto_id) REFERENCES productos (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
