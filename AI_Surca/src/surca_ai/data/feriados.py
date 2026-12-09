"""Feriados nacionales de fecha fija (sin traslados ni Carnaval o Viernes Santo)."""

import pandas as pd

FERIADOS = {(1, 1), (5, 1), (5, 24), (8, 10), (10, 9), (11, 2), (11, 3), (12, 25)}


def dias_feriado(inicio: pd.Timestamp) -> int:
    """Cuántos feriados caen en la semana que empieza en `inicio`."""
    semana = (inicio + pd.Timedelta(days=d) for d in range(7))
    return sum((dia.month, dia.day) in FERIADOS for dia in semana)
