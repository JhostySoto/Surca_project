"""Compara la línea base con los modelos propios y guarda los resultados.

Uso, desde la carpeta AI_Surca:  python -m surca_ai.evaluar
"""

import json
from pathlib import Path

import pandas as pd

from surca_ai.constantes import (
    AVISO_DATOS_PUBLICOS,
    COLUMNA_FAMILIA,
    COLUMNA_PARTICION,
    COLUMNA_VENTAS,
)
from surca_ai.data.cargar import cargar_dataset
from surca_ai.features.construir import construir_caracteristicas
from surca_ai.models.linea_base import estimar_promedio, estimar_ultima_semana
from surca_ai.models.metricas import mae, porcentaje_error, rmse
from surca_ai.models.regresion import CANDIDATOS, entrenar

CARPETA_REPORTES = Path(__file__).resolve().parents[2] / "reports"
FRACCION_VALIDACION = 0.2


def _separar_validacion(entrenamiento: pd.DataFrame) -> tuple[pd.DataFrame, pd.DataFrame]:
    """Deja el último 20 % de cada familia, en el tiempo, para elegir el modelo."""
    ajuste, validacion = [], []
    for _, grupo in entrenamiento.groupby(COLUMNA_FAMILIA):
        corte = int(len(grupo) * (1 - FRACCION_VALIDACION))
        ajuste.append(grupo.iloc[:corte])
        validacion.append(grupo.iloc[corte:])
    return pd.concat(ajuste), pd.concat(validacion)


def _errores(real, estimado) -> dict[str, float]:
    return {
        "mae": mae(real, estimado),
        "rmse": rmse(real, estimado),
        "error_porcentual": porcentaje_error(real, estimado),
    }


def evaluar_horizonte(datos: pd.DataFrame, horizonte: int) -> dict:
    caracteristicas = construir_caracteristicas(datos, horizonte)
    entrenamiento = caracteristicas[caracteristicas[COLUMNA_PARTICION] == "train"]
    prueba = caracteristicas[caracteristicas[COLUMNA_PARTICION] == "test"]

    # Se elige el modelo con la validación, sin mirar la prueba.
    ajuste, validacion = _separar_validacion(entrenamiento)
    puntaje = {}
    for nombre in CANDIDATOS:
        modelo = entrenar(ajuste, horizonte, nombre)
        puntaje[nombre] = mae(validacion[COLUMNA_VENTAS], modelo.estimar(validacion))
    elegido = min(puntaje, key=puntaje.get)

    filas = {
        "Última semana": _errores(prueba[COLUMNA_VENTAS], estimar_ultima_semana(prueba, horizonte)),
        "Promedio de semanas anteriores (línea base)": _errores(
            prueba[COLUMNA_VENTAS], estimar_promedio(prueba, horizonte)
        ),
    }
    por_familia = {}
    modelos = {nombre: entrenar(entrenamiento, horizonte, nombre) for nombre in CANDIDATOS}
    for nombre, modelo in modelos.items():
        filas[nombre] = _errores(prueba[COLUMNA_VENTAS], modelo.estimar(prueba))
    for familia, grupo in prueba.groupby(COLUMNA_FAMILIA):
        por_familia[familia] = {
            "Línea base": _errores(grupo[COLUMNA_VENTAS], estimar_promedio(grupo, horizonte)),
            elegido: _errores(grupo[COLUMNA_VENTAS], modelos[elegido].estimar(grupo)),
        }
    return {
        "horizonte_semanas": horizonte,
        "filas_entrenamiento": len(entrenamiento),
        "filas_validacion": len(validacion),
        "filas_prueba": len(prueba),
        "mae_validacion": puntaje,
        "modelo_elegido": elegido,
        "resultados_prueba": filas,
        "por_familia": por_familia,
    }


def tabla_markdown(resultado: dict) -> str:
    lineas = [
        f"### Estimar {resultado['horizonte_semanas']} semana(s) adelante "
        f"({resultado['filas_prueba']} filas de prueba)",
        "",
        "| Método | MAE | RMSE | Error % |",
        "|---|---:|---:|---:|",
    ]
    for nombre, e in resultado["resultados_prueba"].items():
        lineas.append(f"| {nombre} | {e['mae']:.1f} | {e['rmse']:.1f} | {e['error_porcentual']:.1f} |")
    lineas += ["", f"Modelo elegido con la validación: **{resultado['modelo_elegido']}**.", ""]
    return "\n".join(lineas)


def main() -> None:
    datos = cargar_dataset()
    resultados = [evaluar_horizonte(datos, h) for h in (1, 2)]
    CARPETA_REPORTES.mkdir(exist_ok=True)
    (CARPETA_REPORTES / "resultados_modelo.json").write_text(
        json.dumps(resultados, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    texto = (
        f"# Resultados del modelo de demanda\n\n> {AVISO_DATOS_PUBLICOS}\n\n"
        + "\n".join(tabla_markdown(r) for r in resultados)
    )
    (CARPETA_REPORTES / "resultados_modelo.md").write_text(texto, encoding="utf-8")
    print(texto)


if __name__ == "__main__":
    main()
