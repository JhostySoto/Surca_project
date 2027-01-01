"""Pruebas con datos inventados (simulados)."""

from datetime import date

import pandas as pd
import pytest

from surca_ai.estimar import (
    ORIGEN_PEDIDOS,
    ORIGEN_SIMULADO,
    calcular,
    entrenar_modelos,
    inicio_de_semana,
    serie_para,
)
from surca_ai.evaluar_simulado import resumir_por_semana

HOY = date(2026, 12, 30)


@pytest.fixture(scope="module")
def entrenado():
    pedidos = pd.DataFrame(
        {
            "fecha": pd.date_range("2025-01-05", periods=80, freq="7D").repeat(2),
            "lugar": "Loja",
            "producto": ["Yuca", "Mora"] * 80,
            "cantidad_kg": [90.0, 45.0] * 80,
        }
    )
    datos = resumir_por_semana(pedidos)
    modelos, _ = entrenar_modelos(datos)
    return datos, modelos


def productos(*filas):
    return pd.DataFrame(filas, columns=["id", "nombre", "unidad", "activo", "presentacion_de"])


SIN_PEDIDOS = pd.DataFrame(columns=["producto_id", "cantidad", "creado_en"])


def test_la_semana_empieza_en_domingo():
    assert inicio_de_semana(HOY) == date(2026, 12, 27)


def test_reconoce_el_nombre_con_o_sin_tildes():
    series = ["Papa Súper Chola", "Yuca"]
    assert serie_para("Papá chola", series) == "Papa Súper Chola"
    assert serie_para("Queso", series) is None


def test_estima_dos_semanas_en_la_unidad_del_producto(entrenado):
    datos, modelos = entrenado
    filas = calcular(productos(("a", "Yuca", "Libra", True, None)), SIN_PEDIDOS, datos, modelos, HOY)
    assert [f["semana_inicio"] for f in filas] == [date(2027, 1, 3), date(2027, 1, 10)]
    # Un número de numpy haría fallar el guardado.
    assert all(type(f["cantidad_estimada"]) is float for f in filas)
    assert all(f["es_simulado"] and f["origen_datos"] == ORIGEN_SIMULADO for f in filas)
    assert filas[0]["cantidad_estimada"] == pytest.approx(90 / 0.453592, rel=0.1)


def test_reparte_entre_quienes_publican_lo_mismo(entrenado):
    datos, modelos = entrenado
    dos = productos(("a", "Yuca", "kg", True, None), ("b", "yuca", "kg", True, None))
    filas = calcular(dos, SIN_PEDIDOS, datos, modelos, HOY)
    assert filas[0]["cantidad_estimada"] == pytest.approx(45, rel=0.1)


def test_no_estima_lo_que_no_conoce(entrenado):
    datos, modelos = entrenado
    raros = productos(
        ("a", "Queso", "libra", True, None),
        ("b", "Yuca", "atado", True, None),
        ("c", "Yuca", "kg", False, None),
    )
    assert calcular(raros, SIN_PEDIDOS, datos, modelos, HOY) == []


def test_con_historia_propia_usa_los_pedidos_del_producto(entrenado):
    datos, modelos = entrenado
    pedidos = pd.DataFrame(
        {"producto_id": "a", "cantidad": 10, "creado_en": pd.date_range("2026-10-07", periods=12, freq="7D", tz="UTC")}
    )
    filas = calcular(productos(("a", "Queso", "unidad", True, None)), pedidos, datos, modelos, HOY)
    assert filas[0]["origen_datos"] == ORIGEN_PEDIDOS
    assert filas[0]["cantidad_estimada"] == pytest.approx(10, rel=0.15)


def test_cuenta_las_ventas_de_la_otra_presentacion_en_libras(entrenado):
    datos, modelos = entrenado
    dos = productos(("a", "Queso", "libra", True, None), ("b", "Queso", "quintal", True, "a"))
    fechas = pd.date_range("2026-10-07", periods=12, freq="7D", tz="UTC")
    pedidos = pd.DataFrame({"producto_id": "b", "cantidad": 1, "creado_en": fechas})
    filas = calcular(dos, pedidos, datos, modelos, HOY)
    assert filas[0]["producto_id"] == "a"
    # Un quintal son 100 libras.
    assert filas[0]["cantidad_estimada"] == pytest.approx(100, rel=0.15)
