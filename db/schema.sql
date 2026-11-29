-- Esquema inicial de Surca (MySQL 8).
-- Se ejecuta solo la primera vez que se crea el contenedor (ver docker-compose.yml).

SET NAMES utf8mb4;

CREATE TABLE usuarios (
  id             CHAR(36)      NOT NULL DEFAULT (UUID()),
  -- Identificador de Firebase Authentication. Sale del token verificado, nunca de lo que envía la app.
  -- La contraseña la guarda Firebase: aquí no se almacena.
  firebase_uid   VARCHAR(128)  CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  nombre         VARCHAR(120)  NOT NULL,
  correo         VARCHAR(255)  NOT NULL,
  rol            ENUM('productor', 'comprador') NOT NULL,
  activo         BOOLEAN       NOT NULL DEFAULT TRUE,
  creado_en      DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  actualizado_en DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  UNIQUE KEY uq_usuarios_firebase (firebase_uid),
  UNIQUE KEY uq_usuarios_correo (correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE productos (
  id                    CHAR(36)     NOT NULL DEFAULT (UUID()),
  productor_id          CHAR(36)     NOT NULL,
  nombre                VARCHAR(120) NOT NULL,
  categoria             ENUM('hortalizas', 'tuberculos', 'cereales', 'frutas', 'lacteos', 'otros') NOT NULL,
  precio_centavos       INT          NOT NULL, -- dólares en centavos
  unidad                VARCHAR(40)  NOT NULL, -- libra, mazorca, etc.
  descripcion           VARCHAR(500) NOT NULL DEFAULT '',
  imagen_clave          VARCHAR(255) NULL,     -- nombre del archivo en el almacenamiento de fotos
  cantidad_disponible   INT          NOT NULL, -- lo que todavía se puede pedir
  cantidad_reservada    INT          NOT NULL DEFAULT 0, -- apartado en pedidos que no se entregan aún
  activo                BOOLEAN      NOT NULL DEFAULT TRUE, -- un producto con pedidos se desactiva, no se borra
  -- Evita publicar dos veces el mismo producto si la app repite el envío.
  clave_idempotencia    VARCHAR(100) NOT NULL,
  creado_en             DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  actualizado_en        DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  UNIQUE KEY uq_productos_idempotencia (productor_id, clave_idempotencia),
  KEY idx_productos_categoria (categoria, activo),
  CONSTRAINT ck_productos_precio CHECK (precio_centavos > 0),
  CONSTRAINT ck_productos_cantidad CHECK (cantidad_disponible >= 0),
  CONSTRAINT ck_productos_reservada CHECK (cantidad_reservada >= 0),
  CONSTRAINT fk_productos_productor FOREIGN KEY (productor_id) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE pedidos (
  id                    CHAR(36)     NOT NULL DEFAULT (UUID()),
  comprador_id          CHAR(36)     NOT NULL,
  producto_id           CHAR(36)     NOT NULL,
  -- Copia de lo que se compró: no cambia aunque el productor edite su publicación.
  nombre_producto       VARCHAR(120) NOT NULL,
  unidad                VARCHAR(40)  NOT NULL,
  precio_unitario_centavos INT       NOT NULL,
  cantidad              INT          NOT NULL,
  total_centavos        INT          NOT NULL,
  estado                ENUM('enviado', 'confirmado', 'rechazado', 'entregado') NOT NULL DEFAULT 'enviado',
  -- La app manda una clave única por pedido. Si la repite, el servidor no crea un segundo pedido
  -- (el índice único falla con ER_DUP_ENTRY y la API devuelve el pedido ya guardado).
  clave_idempotencia    VARCHAR(100) NOT NULL,
  creado_en             DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  actualizado_en        DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  UNIQUE KEY uq_pedidos_idempotencia (comprador_id, clave_idempotencia),
  KEY idx_pedidos_comprador (comprador_id, creado_en),
  KEY idx_pedidos_producto (producto_id, estado),
  CONSTRAINT ck_pedidos_cantidad CHECK (cantidad > 0),
  CONSTRAINT ck_pedidos_precio CHECK (precio_unitario_centavos > 0),
  CONSTRAINT ck_pedidos_total CHECK (total_centavos = precio_unitario_centavos * cantidad),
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
  origen_datos        VARCHAR(60)   NOT NULL DEFAULT 'simulados', -- de dónde salieron los datos
  generado_en         DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  UNIQUE KEY uq_estimaciones_producto_semana (producto_id, semana_inicio),
  CONSTRAINT ck_estimaciones_cantidad CHECK (cantidad_estimada >= 0),
  CONSTRAINT fk_estimaciones_producto FOREIGN KEY (producto_id) REFERENCES productos (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Lo único que AI_Surca puede leer de los pedidos: sin nombres, correos ni compradores.
CREATE VIEW v_demanda_pedidos AS
  SELECT producto_id, cantidad, estado, creado_en FROM pedidos;
