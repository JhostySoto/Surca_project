"""Variables que el modelo puede conocer al momento de estimar.

Para estimar `horizonte` semanas hacia adelante solo se usan ventas ya
ocurridas: el rezago más reciente es el de `horizonte` semanas atrás. Las
variables que no se saben de antemano (petróleo, transacciones) no se usan.
"""

import pandas as pd

from surca_ai.constantes import (
    COLUMNA_FAMILIA,
    COLUMNA_FECHA,
    COLUMNA_VENTAS,
    REZAGOS,
)

CALENDARIO = ["mes", "semana_anio", "sen_semana", "cos_semana", "dias_feriado", "hay_evento"]


def columnas_rezago(horizonte: int) -> list[str]:
    return [f"rezago_{horizonte + i}" for i in range(REZAGOS)]


def construir_caracteristicas(datos: pd.DataFrame, horizonte: int = 1) -> pd.DataFrame:
    """Agrega los rezagos de ventas de cada familia y descarta las filas sin historia."""
    if horizonte < 1:
        raise ValueError("El horizonte es de al menos una semana")
    datos = datos.sort_values([COLUMNA_FAMILIA, COLUMNA_FECHA]).copy()
    grupo = datos.groupby(COLUMNA_FAMILIA)[COLUMNA_VENTAS]
    for columna, atras in zip(columnas_rezago(horizonte), range(horizonte, horizonte + REZAGOS)):
        datos[columna] = grupo.shift(atras)
    return datos.dropna(subset=columnas_rezago(horizonte)).reset_index(drop=True)
