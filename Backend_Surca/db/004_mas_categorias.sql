-- Más categorías para el filtro de alimentos.
ALTER TYPE categoria_producto ADD VALUE IF NOT EXISTS 'legumbres' BEFORE 'otros';
ALTER TYPE categoria_producto ADD VALUE IF NOT EXISTS 'hierbas' BEFORE 'otros';
ALTER TYPE categoria_producto ADD VALUE IF NOT EXISTS 'huevos' BEFORE 'otros';
ALTER TYPE categoria_producto ADD VALUE IF NOT EXISTS 'carnes' BEFORE 'otros';
ALTER TYPE categoria_producto ADD VALUE IF NOT EXISTS 'cafe' BEFORE 'otros';
ALTER TYPE categoria_producto ADD VALUE IF NOT EXISTS 'dulces' BEFORE 'otros';
