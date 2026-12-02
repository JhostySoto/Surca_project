"""Métricas de error."""

import numpy as np


def mae(real, estimado) -> float:
    """Error absoluto medio, en las mismas unidades de las ventas."""
    return float(np.mean(np.abs(np.asarray(real) - np.asarray(estimado))))


def rmse(real, estimado) -> float:
    """Raíz del error cuadrático medio: castiga más los errores grandes."""
    return float(np.sqrt(np.mean((np.asarray(real) - np.asarray(estimado)) ** 2)))


def porcentaje_error(real, estimado) -> float:
    """Error absoluto medio como porcentaje de las ventas reales."""
    real = np.asarray(real, dtype=float)
    return float(np.mean(np.abs(real - np.asarray(estimado)) / np.abs(real)) * 100)
