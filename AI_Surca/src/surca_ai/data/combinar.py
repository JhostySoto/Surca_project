"""Saca de otras fuentes los patrones con los que se arma la simulación.

- Reporte del MAG: cómo cambia el precio mayorista de cada mes.
- Datos públicos de Kaggle (familia PRODUCE): meses fuertes y flojos, y feriados.

El resultado sigue siendo simulado: solo se toman las formas, no los pedidos.
"""

from dataclasses import dataclass

import numpy as np
import pandas as pd

# Supuesto: si el precio sube 10 %, se pide cerca de 3 % menos.
ELASTICIDAD_SUPUESTA = -0.3
LIMITES_PRECIO = (0.6, 1.6)
MESES_PARA_TENDENCIA = 24
FAMILIA_PUBLICA = "PRODUCE"
MESES = range(1, 13)


@dataclass
class Temporadas:
    """Factores sobre lo normal (1.0 = una semana común)."""

    por_mes: dict[int, float]
    feriado: float


def temporadas_publicas(datos: pd.DataFrame) -> Temporadas:
    """Meses y feriados según las ventas semanales de frutas y verduras de Kaggle."""
    ventas = datos[datos.familia == FAMILIA_PUBLICA]
    if "atipico" in ventas:
        ventas = ventas[ventas.atipico == 0]
    # La columna `mes` del archivo viene escalada: el mes se toma de la fecha.
    mes = pd.to_datetime(ventas.semana).dt.month
    if mes.nunique() < 12:
        raise ValueError("Los datos públicos no cubren los doce meses")
    relativo = ventas.ventas_semana / ventas.ventas_semana.mean()
    por_mes = relativo.groupby(mes).mean()
    # El efecto del feriado se mide dentro de cada mes, para no mezclarlo con la temporada.
    ajustado = relativo / mes.map(por_mes)
    con = ajustado[ventas.dias_feriado > 0]
    sin = ajustado[ventas.dias_feriado == 0]
    feriado = float(con.mean() / sin.mean()) if len(con) and len(sin) else 1.0
    return Temporadas({int(m): float(v) for m, v in por_mes.items()}, feriado)


def completar_meses(valores: dict[int, float]) -> dict[int, float]:
    """Rellena los meses sin dato uniendo en línea recta los vecinos del año."""
    conocidos = sorted(valores)
    completos = np.interp(list(MESES), conocidos, [valores[m] for m in conocidos], period=12)
    return {mes: float(v) for mes, v in zip(MESES, completos)}


def precios_por_mes(reporte: pd.DataFrame, provincias: tuple[str, ...], nombre_mag: str) -> dict[int, float]:
    """Precio mayorista de cada mes frente a lo normal de ese producto y lugar."""
    todos = reporte[reporte.NOMBRE_PRODUCTO == nombre_mag]
    cercanos = todos[todos.PROV.isin(provincias)]
    usados = cercanos if not cercanos.empty else todos
    fecha = pd.to_datetime(usados.FECHA_TOMA, format="%m/%d/%Y")
    mensual = usados.PRECIO_KILO.groupby(fecha.dt.to_period("M")).median()
    mensual = mensual.reindex(pd.period_range(mensual.index.min(), mensual.index.max(), freq="M"))
    if mensual.count() >= MESES_PARA_TENDENCIA:
        # Con varios años se compara cada mes con su propio año, para quitar la tendencia.
        relativo = mensual / mensual.rolling(13, center=True, min_periods=9).mean()
        relativo = relativo.groupby(relativo.index.month).median().dropna()
    else:
        mes = fecha.dt.month
        relativo = usados.PRECIO_KILO.groupby(mes).median() / usados.PRECIO_KILO.median()
    completos = completar_meses(relativo.to_dict())
    return {m: float(np.clip(v, *LIMITES_PRECIO)) for m, v in completos.items()}
