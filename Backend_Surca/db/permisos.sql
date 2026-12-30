-- Cuentas de PostgreSQL con permisos limitados. Se ejecuta como administrador después de schema.sql.
-- Las contraseñas se generan al desplegar y se guardan como secretos: nunca en Git.
-- Antes de ejecutarlo, reemplaza CAMBIAR_API y CAMBIAR_IA. Al conectarte desde la nube usa SSL.
-- Como las tablas tienen seguridad por filas, cada cuenta necesita sus políticas además de los permisos.

-- La API: lee y escribe datos, sin cambiar el esquema.
CREATE ROLE surca_api LOGIN PASSWORD 'CAMBIAR_API';
GRANT USAGE ON SCHEMA public TO surca_api;
GRANT SELECT, INSERT, UPDATE, DELETE ON usuarios, productos, pedidos, estimaciones TO surca_api;
CREATE POLICY api_usuarios ON usuarios FOR ALL TO surca_api USING (true) WITH CHECK (true);
CREATE POLICY api_productos ON productos FOR ALL TO surca_api USING (true) WITH CHECK (true);
CREATE POLICY api_pedidos ON pedidos FOR ALL TO surca_api USING (true) WITH CHECK (true);
CREATE POLICY api_estimaciones ON estimaciones FOR ALL TO surca_api USING (true) WITH CHECK (true);

-- El script de AI_Surca: sin la tabla de usuarios, sin borrar y sin cambiar el esquema.
CREATE ROLE surca_ia LOGIN PASSWORD 'CAMBIAR_IA' CONNECTION LIMIT 3;
GRANT USAGE ON SCHEMA public TO surca_ia;
GRANT SELECT ON v_demanda_pedidos TO surca_ia;
GRANT SELECT (id, nombre, categoria, unidad, activo, presentacion_de) ON productos TO surca_ia;
GRANT SELECT, INSERT, UPDATE ON estimaciones TO surca_ia;
CREATE POLICY ia_productos ON productos FOR SELECT TO surca_ia USING (true);
CREATE POLICY ia_estimaciones_leer ON estimaciones FOR SELECT TO surca_ia USING (true);
CREATE POLICY ia_estimaciones_insertar ON estimaciones FOR INSERT TO surca_ia WITH CHECK (true);
CREATE POLICY ia_estimaciones_actualizar ON estimaciones FOR UPDATE TO surca_ia USING (true) WITH CHECK (true);
