"""Modelos propios de regresión de la demanda."""

from dataclasses import dataclass

import numpy as np
import pandas as pd
from sklearn.ensemble import GradientBoostingRegressor, RandomForestRegressor
from sklearn.linear_model import Ridge

from surca_ai.constantes import COLUMNA_FAMILIA, COLUMNA_VENTAS
from surca_ai.features.construir import CALENDARIO, columnas_rezago

# Hiperparámetros fijos y modestos: hay pocas filas y no se quiere sobreajustar.
CANDIDATOS = {
    "Regresión lineal (Ridge)": lambda: Ridge(alpha=1.0),
    "Bosque aleatorio": lambda: RandomForestRegressor(
        n_estimators=200, max_depth=4, min_samples_leaf=3, random_state=0
    ),
    "Gradient boosting": lambda: GradientBoostingRegressor(
        n_estimators=150, max_depth=2, learning_rate=0.05, random_state=0
    ),
}


@dataclass
class ModeloDemanda:
    """Un modelo con las escalas por familia que necesita para estimar."""

    nombre: str
    modelo: object
    horizonte: int
    escalas: dict[str, float]
    columnas: list[str]

    def estimar(self, caracteristicas: pd.DataFrame) -> np.ndarray:
        escala = caracteristicas[COLUMNA_FAMILIA].map(self.escalas).to_numpy()
        relativo = self.modelo.predict(_matriz(caracteristicas, self.horizonte, self.escalas)[self.columnas])
        return relativo * escala


def _matriz(datos: pd.DataFrame, horizonte: int, escalas: dict[str, float]) -> pd.DataFrame:
    """Las ventas se expresan como proporción de lo normal de cada familia, para
    que huevos (cientos) y frutas y verduras (miles) se parezcan."""
    escala = datos[COLUMNA_FAMILIA].map(escalas)
    rezagos = columnas_rezago(horizonte)
    matriz = datos[rezagos].div(escala, axis=0)
    matriz["media_rezagos"] = matriz[rezagos].mean(axis=1)
    for columna in CALENDARIO:
        matriz[columna] = datos[columna]
    familias = pd.get_dummies(datos[COLUMNA_FAMILIA], prefix="familia", dtype=float)
    # Se unen de una sola vez: con muchas series, una por una es muy lento.
    familias = familias.reindex(columns=[f"familia_{f}" for f in escalas], fill_value=0.0)
    matriz = pd.concat([matriz, familias], axis=1)
    return matriz


def calcular_escalas(entrenamiento: pd.DataFrame) -> dict[str, float]:
    return entrenamiento.groupby(COLUMNA_FAMILIA)[COLUMNA_VENTAS].mean().to_dict()


def entrenar(
    entrenamiento: pd.DataFrame, horizonte: int, nombre: str
) -> ModeloDemanda:
    escalas = calcular_escalas(entrenamiento)
    matriz = _matriz(entrenamiento, horizonte, escalas)
    objetivo = entrenamiento[COLUMNA_VENTAS] / entrenamiento[COLUMNA_FAMILIA].map(escalas)
    modelo = CANDIDATOS[nombre]()
    modelo.fit(matriz, objetivo)
    return ModeloDemanda(nombre, modelo, horizonte, escalas, list(matriz.columns))
