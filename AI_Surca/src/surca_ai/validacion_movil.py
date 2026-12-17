"""Validación por tiempo móvil: varias pruebas en fechas distintas.

Una sola partición (entrenar con lo antiguo y probar con lo último) depende de
la suerte de esas semanas. Aquí se repite: en cada vuelta se entrena solo con
lo que pasó antes de una fecha de corte y se prueba con las semanas que siguen.
Cada corte avanza en el tiempo, así que nunca se mira el futuro.

Uso, desde la carpeta AI_Surca (con PYTHONUTF8=1):
    python -m surca_ai.validacion_movil
"""

import json

import numpy as np
import pandas as pd

from surca_ai.constantes import (
    AVISO_SIMULADO,
    COLUMNA_FAMILIA,
    COLUMNA_FECHA,
    COLUMNA_VENTAS,
)
from surca_ai.data.simular import RUTA_PEDIDOS
from surca_ai.evaluar import CARPETA_REPORTES
from surca_ai.evaluar_simulado import resumir_por_semana
from surca_ai.features.construir import construir_caracteristicas
from surca_ai.models.linea_base import estimar_promedio, estimar_ultima_semana
from surca_ai.models.metricas import mae, rmse
from surca_ai.models.regresion import CANDIDATOS, entrenar

VUELTAS = 6
SEMANAS_DE_PRUEBA = 8
LINEA_BASE = "Promedio de semanas anteriores (línea base)"


def cortes(semanas: pd.Series, vueltas: int = VUELTAS, ventana: int = SEMANAS_DE_PRUEBA) -> list[pd.Timestamp]:
    """Fechas de corte: las últimas `vueltas` ventanas, una tras otra."""
    todas = sorted(semanas.unique())
    if len(todas) < (vueltas + 1) * ventana:
        raise ValueError("Hay muy pocas semanas para tantas vueltas")
    return [todas[len(todas) - ventana * (vueltas - i)] for i in range(vueltas)]


def evaluar_movil(
    datos: pd.DataFrame,
    horizonte: int,
    vueltas: int = VUELTAS,
    ventana: int = SEMANAS_DE_PRUEBA,
    metodos: list[str] | None = None,
) -> dict:
    """MAE y RMSE de cada método en cada vuelta, y el promedio de todas."""
    metodos = metodos or list(CANDIDATOS)
    caracteristicas = construir_caracteristicas(datos, horizonte)
    fechas = cortes(datos[COLUMNA_FECHA], vueltas, ventana)
    filas = []
    for numero, corte in enumerate(fechas, start=1):
        fin = corte + pd.Timedelta(weeks=ventana)
        entrenamiento = caracteristicas[caracteristicas[COLUMNA_FECHA] < corte]
        prueba = caracteristicas[
            (caracteristicas[COLUMNA_FECHA] >= corte) & (caracteristicas[COLUMNA_FECHA] < fin)
        ]
        real = prueba[COLUMNA_VENTAS]
        estimados = {
            "Última semana": estimar_ultima_semana(prueba, horizonte),
            LINEA_BASE: estimar_promedio(prueba, horizonte),
        }
        for nombre in metodos:
            estimados[nombre] = entrenar(entrenamiento, horizonte, nombre).estimar(prueba)
        for nombre, estimado in estimados.items():
            filas.append(
                {
                    "vuelta": numero,
                    "corte": str(corte.date()),
                    "metodo": nombre,
                    "mae": mae(real, estimado),
                    "rmse": rmse(real, estimado),
                }
            )
    tabla = pd.DataFrame(filas)
    base = tabla[tabla.metodo == LINEA_BASE].set_index("vuelta").mae
    resumen = {}
    for nombre, grupo in tabla.groupby("metodo", sort=False):
        grupo = grupo.set_index("vuelta")
        gana = int((grupo.mae < base).sum())
        resumen[nombre] = {
            "mae_promedio": float(grupo.mae.mean()),
            "mae_desviacion": float(grupo.mae.std(ddof=1)),
            "rmse_promedio": float(grupo.rmse.mean()),
            "cambio_vs_base_pct": float((grupo.mae.mean() / base.mean() - 1) * 100),
            "vueltas_que_gana_a_la_base": gana,
        }
    return {
        "horizonte_semanas": horizonte,
        "vueltas": vueltas,
        "semanas_por_prueba": ventana,
        "por_vuelta": filas,
        "resumen": resumen,
    }


def tabla_markdown(resultado: dict) -> str:
    n = resultado["vueltas"]
    lineas = [
        f"### Estimar {resultado['horizonte_semanas']} semana(s) adelante "
        f"({n} vueltas de {resultado['semanas_por_prueba']} semanas)",
        "",
        "| Método | MAE promedio | ± entre vueltas | RMSE promedio | Cambio vs. base | Vueltas que gana a la base |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for nombre, r in resultado["resumen"].items():
        lineas.append(
            f"| {nombre} | {r['mae_promedio']:.2f} | {r['mae_desviacion']:.2f} | "
            f"{r['rmse_promedio']:.2f} | {r['cambio_vs_base_pct']:+.1f} % | "
            f"{r['vueltas_que_gana_a_la_base']} de {n} |"
        )
    lineas.append("")
    return "\n".join(lineas)


def main() -> None:
    pedidos = pd.read_csv(RUTA_PEDIDOS, parse_dates=["fecha"], encoding="utf-8-sig")
    datos = resumir_por_semana(pedidos)
    resultados = [evaluar_movil(datos, h) for h in (1, 2)]
    CARPETA_REPORTES.mkdir(exist_ok=True)
    (CARPETA_REPORTES / "validacion_movil_simulado.json").write_text(
        json.dumps(resultados, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    texto = (
        f"# Validación por tiempo móvil (pedidos simulados)\n\n> {AVISO_SIMULADO}\n"
        "> Mide qué tan estable es el método, no la precisión con compradores reales.\n\n"
        + "\n".join(tabla_markdown(r) for r in resultados)
    )
    (CARPETA_REPORTES / "validacion_movil_simulado.md").write_text(texto, encoding="utf-8")
    print(texto)


if __name__ == "__main__":
    main()
