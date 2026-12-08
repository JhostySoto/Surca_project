"""Evalúa el modelo con los pedidos SIMULADOS y estima las próximas 2 semanas.

Uso, desde la carpeta AI_Surca (con PYTHONPATH=src):
    python -m surca_ai.evaluar_simulado
"""

import json

import numpy as np
import pandas as pd

from surca_ai.constantes import AVISO_SIMULADO, SEMANAS_A_ESTIMAR
from surca_ai.data.feriados import dias_feriado
from surca_ai.data.simular import RUTA_PEDIDOS
from surca_ai.evaluar import CARPETA_REPORTES, evaluar_horizonte, tabla_markdown
from surca_ai.features.construir import construir_caracteristicas
from surca_ai.models.regresion import entrenar

FRACCION_PRUEBA = 0.2
SEPARADOR = " | "


def calendario(semanas: pd.Series) -> pd.DataFrame:
    numero = semanas.dt.isocalendar().week.astype(float)
    return pd.DataFrame(
        {
            "mes": semanas.dt.month,
            "semana_anio": numero,
            "sen_semana": np.sin(2 * np.pi * numero / 52),
            "cos_semana": np.cos(2 * np.pi * numero / 52),
            "dias_feriado": [dias_feriado(s) for s in semanas],
            "hay_evento": (semanas.dt.month == 12).astype(float),
        },
        index=semanas.index,
    )


def resumir_por_semana(pedidos: pd.DataFrame) -> pd.DataFrame:
    """Kilos por semana de cada producto en cada lugar. Las semanas empiezan en domingo."""
    pedidos = pedidos.copy()
    dias = (pedidos.fecha.dt.day_of_week + 1) % 7
    pedidos["semana"] = pedidos.fecha - pd.to_timedelta(dias, unit="D")
    pedidos["familia"] = pedidos.lugar + SEPARADOR + pedidos.producto
    tabla = pedidos.pivot_table(index="semana", columns="familia", values="cantidad_kg", aggfunc="sum")
    todas = pd.date_range(tabla.index.min(), tabla.index.max(), freq="7D", name="semana")
    datos = tabla.reindex(todas).fillna(0).reset_index().melt("semana", value_name="ventas_semana")
    corte = todas[int(len(todas) * (1 - FRACCION_PRUEBA))]
    datos["split"] = np.where(datos.semana < corte, "train", "test")
    return pd.concat([datos, calendario(datos.semana)], axis=1)


def estimar_futuro(datos: pd.DataFrame, elegidos: dict[int, str]) -> pd.DataFrame:
    """Estimación de cada lugar y producto para las semanas que siguen."""
    ultima = datos.semana.max()
    recientes = datos[datos.semana > ultima - pd.Timedelta(weeks=4)]
    resumen = recientes.groupby("familia").ventas_semana.sum().rename("kg_ultimas_4_semanas").to_frame()
    resumen["kg_estimados_proximas_2_semanas"] = 0.0
    for horizonte in range(1, SEMANAS_A_ESTIMAR + 1):
        nuevas = pd.DataFrame({"familia": datos.familia.unique()})
        nuevas["semana"] = ultima + pd.Timedelta(weeks=horizonte)
        nuevas["ventas_semana"] = np.nan
        nuevas["split"] = "futuro"
        nuevas = pd.concat([nuevas, calendario(nuevas.semana)], axis=1)
        intermedias = []
        for paso in range(1, horizonte):
            hueco = nuevas.copy()
            hueco["semana"] = ultima + pd.Timedelta(weeks=paso)
            intermedias.append(hueco)
        juntas = pd.concat([datos, *intermedias, nuevas], ignore_index=True)
        car = construir_caracteristicas(juntas, horizonte)
        modelo = entrenar(car[car.split.isin(["train", "test"])], horizonte, elegidos[horizonte])
        futuro = car[car.semana == ultima + pd.Timedelta(weeks=horizonte)]
        estimado = pd.Series(np.maximum(0, modelo.estimar(futuro)), index=futuro.familia)
        resumen["kg_estimados_proximas_2_semanas"] += estimado
    resumen = resumen.reset_index()
    resumen[["lugar", "producto"]] = resumen.familia.str.split(SEPARADOR, regex=False, expand=True)
    resumen["es_simulado"] = True
    columnas = ["lugar", "producto", "kg_ultimas_4_semanas", "kg_estimados_proximas_2_semanas", "es_simulado"]
    return resumen[columnas].sort_values(
        ["lugar", "kg_estimados_proximas_2_semanas"], ascending=[True, False]
    ).round(1)


def main() -> None:
    pedidos = pd.read_csv(RUTA_PEDIDOS, parse_dates=["fecha"], encoding="utf-8-sig")
    datos = resumir_por_semana(pedidos)
    resultados = [evaluar_horizonte(datos, h) for h in (1, 2)]
    estimaciones = estimar_futuro(datos, {r["horizonte_semanas"]: r["modelo_elegido"] for r in resultados})
    CARPETA_REPORTES.mkdir(exist_ok=True)
    (CARPETA_REPORTES / "resultados_simulado.json").write_text(
        json.dumps(resultados, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    texto = (
        f"# Resultados con pedidos simulados\n\n> {AVISO_SIMULADO}\n"
        "> Sirven para probar el proceso. No miden la precisión con compradores reales.\n\n"
        + "\n".join(tabla_markdown(r) for r in resultados)
    )
    (CARPETA_REPORTES / "resultados_simulado.md").write_text(texto, encoding="utf-8")
    estimaciones.to_csv(CARPETA_REPORTES / "estimaciones_simuladas.csv", index=False, encoding="utf-8-sig")
    print(texto)
    print(estimaciones[estimaciones.lugar == "Loja"].to_string(index=False))


if __name__ == "__main__":
    main()
