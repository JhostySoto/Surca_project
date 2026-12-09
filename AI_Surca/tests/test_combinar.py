import pandas as pd
import pytest

from surca_ai.data.combinar import Temporadas, completar_meses, temporadas_publicas
from surca_ai.data.simular import LUGARES, PRODUCTOS, simular_pedidos

PRECIOS = {(lugar, producto): (0.5, "PRUEBA") for lugar in LUGARES for producto in PRODUCTOS}


def test_los_meses_sin_precio_se_rellenan_entre_sus_vecinos():
    meses = completar_meses({m: 1.0 for m in range(1, 13) if m not in (6, 7)} | {5: 0.9, 8: 1.2})
    assert meses[6] == pytest.approx(1.0)
    assert meses[7] == pytest.approx(1.1)


def test_las_temporadas_salen_de_las_ventas_publicas():
    datos = pd.DataFrame(
        {
            "familia": "PRODUCE",
            "semana": [pd.Timestamp(2020 + a, m, 5) for a in (0, 1) for m in range(1, 13)],
            "ventas_semana": [200.0 if m == 1 else 100.0 for m in range(1, 13)] * 2,
            "dias_feriado": 0.0,
        }
    )
    temporadas = temporadas_publicas(datos)
    assert temporadas.por_mes[1] == pytest.approx(2 * temporadas.por_mes[2])
    assert temporadas.feriado == 1.0


def test_un_mes_fuerte_genera_mas_kilos():
    normal = Temporadas({m: 1.0 for m in range(1, 13)}, 1.0)
    fuerte = Temporadas({m: 2.0 if m == 12 else 1.0 for m in range(1, 13)}, 1.0)
    kilos = [simular_pedidos(PRECIOS, semanas=4, temporadas=t).cantidad_kg.sum() for t in (normal, fuerte)]
    assert kilos[1] > 1.5 * kilos[0]
