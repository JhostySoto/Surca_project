"""Lee el conjunto de datos limpio de ventas semanales."""

from pathlib import Path

import pandas as pd

from surca_ai.constantes import (
    COLUMNA_FAMILIA,
    COLUMNA_FECHA,
    COLUMNA_PARTICION,
    COLUMNA_VENTAS,
)

RUTA_POR_DEFECTO = (
    Path(__file__).resolve().parents[3] / "data" / "processed" / "dataset_limpio_proyecto.csv"
)

_OBLIGATORIAS = {
    COLUMNA_FECHA,
    COLUMNA_FAMILIA,
    COLUMNA_VENTAS,
    COLUMNA_PARTICION,
    "mes",
    "semana_anio",
    "sen_semana",
    "cos_semana",
    "dias_feriado",
    "hay_evento",
}


def cargar_dataset(ruta: Path | str = RUTA_POR_DEFECTO) -> pd.DataFrame:
    """Devuelve el conjunto ordenado por familia y semana."""
    datos = pd.read_csv(ruta, parse_dates=[COLUMNA_FECHA])
    faltan = _OBLIGATORIAS - set(datos.columns)
    if faltan:
        raise ValueError(f"Al conjunto de datos le faltan columnas: {sorted(faltan)}")
    return datos.sort_values([COLUMNA_FAMILIA, COLUMNA_FECHA]).reset_index(drop=True)
