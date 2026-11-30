-- Cuentas de MySQL con permisos limitados. Se ejecuta como administrador después de schema.sql.
-- Las contraseñas se generan al desplegar y se guardan como secretos: nunca en Git.
-- Antes de ejecutarlo, reemplaza CAMBIAR_API y CAMBIAR_IA. En la nube agrega REQUIRE SSL
-- si el proveedor lo admite.

-- La API: lee y escribe datos, sin cambiar el esquema.
CREATE USER 'surca_api'@'%' IDENTIFIED BY 'CAMBIAR_API';
GRANT SELECT, INSERT, UPDATE, DELETE ON surca.* TO 'surca_api'@'%';

-- El script de AI_Surca: sin la tabla de usuarios, sin borrar y sin cambiar el esquema.
CREATE USER 'surca_ia'@'%' IDENTIFIED BY 'CAMBIAR_IA' WITH MAX_USER_CONNECTIONS 3;
GRANT SELECT ON surca.v_demanda_pedidos TO 'surca_ia'@'%';
GRANT SELECT (id, categoria, unidad) ON surca.productos TO 'surca_ia'@'%';
GRANT SELECT, INSERT, UPDATE ON surca.estimaciones TO 'surca_ia'@'%';
