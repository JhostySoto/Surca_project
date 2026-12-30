-- Cambio 011: versión en inglés de lo que escribe el productor. Solo agrega.
-- Se aplica con: pnpm db:migrar local  |  pnpm db:migrar supabase
-- Vacío (NULL) significa que todavía no se ha traducido.

ALTER TABLE productos ADD COLUMN nombre_en varchar(250) NULL, ADD COLUMN descripcion_en varchar(1000) NULL;
ALTER TABLE locales ADD COLUMN historia_en varchar(600) NULL;

-- Si cambia el texto en español, la traducción anterior deja de valer.
CREATE FUNCTION olvidar_traduccion_producto() RETURNS trigger AS $$
BEGIN
  IF NEW.nombre IS DISTINCT FROM OLD.nombre THEN NEW.nombre_en := NULL; END IF;
  IF NEW.descripcion IS DISTINCT FROM OLD.descripcion THEN NEW.descripcion_en := NULL; END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;

CREATE FUNCTION olvidar_traduccion_local() RETURNS trigger AS $$
BEGIN
  IF NEW.historia IS DISTINCT FROM OLD.historia THEN NEW.historia_en := NULL; END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;

CREATE TRIGGER tr_productos_traduccion BEFORE UPDATE ON productos
  FOR EACH ROW EXECUTE FUNCTION olvidar_traduccion_producto();
CREATE TRIGGER tr_locales_traduccion BEFORE UPDATE ON locales
  FOR EACH ROW EXECUTE FUNCTION olvidar_traduccion_local();
