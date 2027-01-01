import pandas as pd

from surca_ai.tendencias import tendencias


def test_ordena_por_consumo_y_marca_el_rumbo():
    # Cifras simuladas.
    datos = pd.DataFrame(
        {
            "lugar": ["Loja", "Loja", "Quito"],
            "producto": ["Yuca", "Mora", "Banano"],
            "kg_ultimas_4_semanas": [100.0, 100.0, 100.0],
            "kg_estimados_proximas_2_semanas": [30.0, 51.0, 99.0],
        }
    )
    assert tendencias(datos) == [("Mora", 112, 0), ("Yuca", 66, -1)]
