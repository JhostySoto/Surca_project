"""Constantes compartidas del modelo de demanda de Surca."""

# Cuántas semanas hacia adelante estimamos (alcance del semestre).
SEMANAS_A_ESTIMAR = 2

# Todo dato de entrenamiento es simulado y debe quedar claro en todo lugar.
AVISO_SIMULADO = "Datos simulados: no son pedidos reales."

# Mientras no existan pedidos de Surca, el modelo se prueba con un conjunto de
# datos público de Kaggle (ventas semanales de supermercados en Ecuador). No son
# pedidos de Surca y los resultados no se pueden presentar como si lo fueran.
AVISO_DATOS_PUBLICOS = (
    "Datos públicos de Kaggle (ventas de supermercados): no son pedidos de Surca."
)

# Columnas del conjunto de datos que se usan.
COLUMNA_FECHA = "semana"
COLUMNA_FAMILIA = "familia"
COLUMNA_VENTAS = "ventas_semana"
COLUMNA_PARTICION = "split"

# Cuántos rezagos semanales de ventas ve el modelo.
REZAGOS = 4
