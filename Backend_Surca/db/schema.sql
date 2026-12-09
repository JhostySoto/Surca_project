-- Esquema de Surca para PostgreSQL (Supabase o una instalación propia).
-- Se ejecuta una sola vez en una base vacía. En Supabase, pégalo en SQL Editor.
-- En el contenedor de desarrollo se ejecuta solo la primera vez (ver docker-compose.yml).

-- Tipos con valores fijos
CREATE TYPE rol_usuario AS ENUM ('productor', 'comprador');
CREATE TYPE categoria_producto AS ENUM ('hortalizas', 'tuberculos', 'cereales', 'frutas', 'lacteos', 'otros');
CREATE TYPE estado_pedido AS ENUM ('enviado', 'confirmado', 'rechazado', 'entregado');

-- Pone la fecha de actualización cada vez que cambia una fila.
CREATE FUNCTION poner_actualizado_en() RETURNS trigger AS $$
BEGIN
  NEW.actualizado_en = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TABLE usuarios (
  id             uuid          NOT NULL DEFAULT gen_random_uuid(),
  -- Identificador de Firebase Authentication. Sale del token verificado, nunca de lo que envía la app.
  -- La contraseña la guarda Firebase: aquí no se almacena.
  firebase_uid   varchar(128)  NOT NULL,
  nombre         varchar(120)  NOT NULL,
  correo         varchar(255)  NOT NULL,
  rol            rol_usuario   NOT NULL,
  activo         boolean       NOT NULL DEFAULT TRUE,
  creado_en      timestamptz(3) NOT NULL DEFAULT now(),
  actualizado_en timestamptz(3) NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  CONSTRAINT uq_usuarios_firebase UNIQUE (firebase_uid)
);
-- El correo no distingue mayúsculas de minúsculas.
CREATE UNIQUE INDEX uq_usuarios_correo ON usuarios (lower(correo));

CREATE TABLE productos (
  id                    uuid         NOT NULL DEFAULT gen_random_uuid(),
  productor_id          uuid         NOT NULL,
  nombre                varchar(120) NOT NULL,
  categoria             categoria_producto NOT NULL,
  precio_centavos       integer      NOT NULL, -- dólares en centavos
  unidad                varchar(40)  NOT NULL, -- libra, mazorca, etc.
  descripcion           varchar(500) NOT NULL DEFAULT '',
  imagen_clave          varchar(255) NULL,     -- nombre del archivo en el almacenamiento de fotos
  cantidad_disponible   integer      NOT NULL, -- lo que todavía se puede pedir
  cantidad_reservada    integer      NOT NULL DEFAULT 0, -- apartado en pedidos que no se entregan aún
  activo                boolean      NOT NULL DEFAULT TRUE, -- un producto con pedidos se desactiva, no se borra
  -- Evita publicar dos veces el mismo producto si la app repite el envío.
  clave_idempotencia    varchar(100) NOT NULL,
  creado_en             timestamptz(3) NOT NULL DEFAULT now(),
  actualizado_en        timestamptz(3) NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  CONSTRAINT uq_productos_idempotencia UNIQUE (productor_id, clave_idempotencia),
  CONSTRAINT ck_productos_precio CHECK (precio_centavos > 0),
  CONSTRAINT ck_productos_cantidad CHECK (cantidad_disponible >= 0),
  CONSTRAINT ck_productos_reservada CHECK (cantidad_reservada >= 0),
  CONSTRAINT fk_productos_productor FOREIGN KEY (productor_id) REFERENCES usuarios (id)
);
CREATE INDEX idx_productos_categoria ON productos (categoria, activo);
CREATE INDEX idx_productos_productor ON productos (productor_id);

CREATE TABLE pedidos (
  id                    uuid         NOT NULL DEFAULT gen_random_uuid(),
  comprador_id          uuid         NOT NULL,
  producto_id           uuid         NOT NULL,
  -- Copia de lo que se compró: no cambia aunque el productor edite su publicación.
  nombre_producto       varchar(120) NOT NULL,
  unidad                varchar(40)  NOT NULL,
  precio_unitario_centavos integer   NOT NULL,
  cantidad              integer      NOT NULL,
  total_centavos        integer      NOT NULL,
  estado                estado_pedido NOT NULL DEFAULT 'enviado',
  -- La app manda una clave única por pedido. Si la repite, el servidor no crea un segundo pedido
  -- (el índice único falla con el código 23505 y la API devuelve el pedido ya guardado).
  clave_idempotencia    varchar(100) NOT NULL,
  creado_en             timestamptz(3) NOT NULL DEFAULT now(),
  actualizado_en        timestamptz(3) NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  CONSTRAINT uq_pedidos_idempotencia UNIQUE (comprador_id, clave_idempotencia),
  CONSTRAINT ck_pedidos_cantidad CHECK (cantidad > 0),
  CONSTRAINT ck_pedidos_precio CHECK (precio_unitario_centavos > 0),
  CONSTRAINT ck_pedidos_total CHECK (total_centavos = precio_unitario_centavos * cantidad),
  CONSTRAINT fk_pedidos_comprador FOREIGN KEY (comprador_id) REFERENCES usuarios (id),
  CONSTRAINT fk_pedidos_producto FOREIGN KEY (producto_id) REFERENCES productos (id)
);
CREATE INDEX idx_pedidos_comprador ON pedidos (comprador_id, creado_en);
CREATE INDEX idx_pedidos_producto ON pedidos (producto_id, estado);

-- La escribe el script de AI_Surca una vez al día. La API solo la lee.
CREATE TABLE estimaciones (
  id                  uuid          NOT NULL DEFAULT gen_random_uuid(),
  producto_id         uuid          NOT NULL,
  semana_inicio       date          NOT NULL,
  cantidad_estimada   numeric(10,2) NOT NULL,
  es_simulado         boolean       NOT NULL DEFAULT TRUE, -- los datos de entrenamiento son simulados
  origen_datos        varchar(60)   NOT NULL DEFAULT 'simulados', -- de dónde salieron los datos
  generado_en         timestamptz(3) NOT NULL DEFAULT now(),
  PRIMARY KEY (id),
  CONSTRAINT uq_estimaciones_producto_semana UNIQUE (producto_id, semana_inicio),
  CONSTRAINT ck_estimaciones_cantidad CHECK (cantidad_estimada >= 0),
  CONSTRAINT fk_estimaciones_producto FOREIGN KEY (producto_id) REFERENCES productos (id)
);

CREATE TRIGGER tr_usuarios_actualizado BEFORE UPDATE ON usuarios
  FOR EACH ROW EXECUTE FUNCTION poner_actualizado_en();
CREATE TRIGGER tr_productos_actualizado BEFORE UPDATE ON productos
  FOR EACH ROW EXECUTE FUNCTION poner_actualizado_en();
CREATE TRIGGER tr_pedidos_actualizado BEFORE UPDATE ON pedidos
  FOR EACH ROW EXECUTE FUNCTION poner_actualizado_en();

-- Lo único que AI_Surca puede leer de los pedidos: sin nombres, correos ni compradores.
CREATE VIEW v_demanda_pedidos AS
  SELECT producto_id, cantidad, estado, creado_en FROM pedidos;

-- Seguridad por filas. Sin políticas, nadie que no sea el dueño de las tablas ve ni cambia nada.
-- En Supabase esto cierra la API automática: la app nunca toca estas tablas directo,
-- solo la API de Surca, con una cuenta a la que db/permisos.sql le da sus propias políticas.
ALTER TABLE usuarios ENABLE ROW LEVEL SECURITY;
ALTER TABLE productos ENABLE ROW LEVEL SECURITY;
ALTER TABLE pedidos ENABLE ROW LEVEL SECURITY;
ALTER TABLE estimaciones ENABLE ROW LEVEL SECURITY;

-- Supabase da permisos de forma automática a sus cuentas anon y authenticated. Se quitan.
-- En una instalación propia esas cuentas no existen y este bloque no hace nada.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON usuarios, productos, pedidos, estimaciones, v_demanda_pedidos FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON usuarios, productos, pedidos, estimaciones, v_demanda_pedidos FROM authenticated;
  END IF;
END $$;
