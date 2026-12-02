"""Línea base: el promedio de las semanas anteriores."""

import pandas as pd

from surca_ai.features.construir import columnas_rezago


def estimar_promedio(caracteristicas: pd.DataFrame, horizonte: int) -> pd.Series:
    """Promedio de los rezagos que se conocen al estimar."""
    return caracteristicas[columnas_rezago(horizonte)].mean(axis=1)


def estimar_ultima_semana(caracteristicas: pd.DataFrame, horizonte: int) -> pd.Series:
    """Repite lo último que se vendió, como referencia extra."""
    return caracteristicas[columnas_rezago(horizonte)[0]]
