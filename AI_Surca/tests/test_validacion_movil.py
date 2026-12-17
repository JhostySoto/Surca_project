import numpy as np
import pandas as pd
import pytest

from surca_ai.validacion_movil import LINEA_BASE, cortes, evaluar_movil


def _datos(semanas=60):
    """Dos familias con ventas simples: una constante y otra que sube."""
    fechas = pd.date_range("2024-01-07", periods=semanas, freq="7D")
    filas = []
    for familia, base, pendiente in (("A", 100.0, 0.0), ("B", 50.0, 1.0)):
        for i, fecha in enumerate(fechas):
            filas.append(
                {
                    "semana": fecha,
                    "familia": familia,
                    "ventas_semana": base + pendiente * i + (i % 3),
                    "split": "train",
                    "mes": fecha.month,
                    "semana_anio": float(fecha.isocalendar().week),
                    "sen_semana": 0.0,
                    "cos_semana": 1.0,
                    "dias_feriado": 0.0,
                    "hay_evento": 0.0,
                }
            )
    return pd.DataFrame(filas)


def test_los_cortes_avanzan_en_el_tiempo_y_terminan_cerca_del_final():
    datos = _datos()
    fechas = cortes(datos.semana, vueltas=3, ventana=4)
    assert fechas == sorted(fechas)
    assert fechas[1] - fechas[0] == pd.Timedelta(weeks=4)
    assert fechas[-1] + pd.Timedelta(weeks=4) == datos.semana.max() + pd.Timedelta(weeks=1)


def test_pocas_semanas_para_tantas_vueltas_da_error():
    with pytest.raises(ValueError):
        cortes(_datos(10).semana, vueltas=6, ventana=8)


def test_cada_vuelta_prueba_solo_semanas_despues_del_corte():
    resultado = evaluar_movil(_datos(), 1, vueltas=3, ventana=4, metodos=["Regresión lineal (Ridge)"])
    filas = pd.DataFrame(resultado["por_vuelta"])
    assert set(filas.vuelta) == {1, 2, 3}
    assert LINEA_BASE in set(filas.metodo)
    # Los cortes son distintos y van en orden.
    por_vuelta = filas.drop_duplicates("vuelta").corte.tolist()
    assert por_vuelta == sorted(por_vuelta)
    assert len(set(por_vuelta)) == 3


def test_el_resumen_cuenta_las_vueltas_que_gana_a_la_base():
    resultado = evaluar_movil(_datos(), 1, vueltas=3, ventana=4, metodos=["Regresión lineal (Ridge)"])
    resumen = resultado["resumen"]
    assert resumen[LINEA_BASE]["cambio_vs_base_pct"] == pytest.approx(0.0)
    assert resumen[LINEA_BASE]["vueltas_que_gana_a_la_base"] == 0
    assert 0 <= resumen["Regresión lineal (Ridge)"]["vueltas_que_gana_a_la_base"] <= 3
    assert np.isfinite(resumen["Regresión lineal (Ridge)"]["mae_desviacion"])
