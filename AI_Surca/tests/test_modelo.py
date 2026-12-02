import numpy as np
import pandas as pd
import pytest

from surca_ai.features.construir import columnas_rezago, construir_caracteristicas
from surca_ai.models.linea_base import estimar_promedio, estimar_ultima_semana
from surca_ai.models.metricas import mae, porcentaje_error, rmse


def _datos(semanas=12):
    fechas = pd.date_range("2020-01-05", periods=semanas, freq="7D")
    filas = []
    for familia, base in (("A", 100.0), ("B", 1000.0)):
        for i, fecha in enumerate(fechas):
            filas.append(
                {
                    "semana": fecha,
                    "familia": familia,
                    "ventas_semana": base + i,
                    "split": "train",
                    "mes": fecha.month,
                    "semana_anio": 0.0,
                    "sen_semana": 0.0,
                    "cos_semana": 1.0,
                    "dias_feriado": 0.0,
                    "hay_evento": 0.0,
                }
            )
    return pd.DataFrame(filas)


def test_metricas_con_numeros_a_mano():
    real, estimado = [10, 20], [12, 16]
    assert mae(real, estimado) == 3.0
    assert rmse(real, estimado) == pytest.approx(np.sqrt((4 + 16) / 2))
    assert porcentaje_error(real, estimado) == pytest.approx((0.2 + 0.2) / 2 * 100)


def test_los_rezagos_solo_usan_ventas_del_pasado():
    car = construir_caracteristicas(_datos(), horizonte=1)
    fila = car[(car.familia == "A") & (car.ventas_semana == 105)].iloc[0]
    # La venta de la semana 5 es 105: el rezago 1 es la de la semana 4.
    assert fila["rezago_1"] == 104
    assert fila["rezago_4"] == 101


def test_con_dos_semanas_no_se_usa_la_semana_anterior():
    car = construir_caracteristicas(_datos(), horizonte=2)
    assert "rezago_1" not in car.columns
    assert columnas_rezago(2)[0] == "rezago_2"
    fila = car[(car.familia == "A") & (car.ventas_semana == 105)].iloc[0]
    assert fila["rezago_2"] == 103


def test_no_se_mezclan_familias_al_calcular_rezagos():
    car = construir_caracteristicas(_datos(), horizonte=1)
    assert car[car.familia == "A"].rezago_1.max() < 200


def test_linea_base_es_el_promedio_de_los_rezagos():
    car = construir_caracteristicas(_datos(), horizonte=1)
    fila = car[(car.familia == "A") & (car.ventas_semana == 105)].index[0]
    # Rezagos 1 a 4 de la semana 5: 104, 103, 102 y 101.
    assert estimar_promedio(car, 1)[fila] == pytest.approx(102.5)
    assert estimar_ultima_semana(car, 1)[fila] == 104
