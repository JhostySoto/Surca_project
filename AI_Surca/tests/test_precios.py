import pandas as pd
import pytest

from surca_ai.data.combinar import precios_por_mes
from surca_ai.data.precios import leer_reportes


def test_se_leen_los_dos_formatos_del_mag(tmp_path):
    historico = tmp_path / "historico.csv"
    historico.write_text(
        "fecha_toma;provincia;nombre_producto;cantidad;precio_presentacion;precio_kilo\n"
        "2020-03-05 00:00:00.000;AZUAY;Limón Sutil;100.00;20.00;0.44\n",
        encoding="latin-1",
    )
    nuevo = tmp_path / "nuevo.csv"
    nuevo.write_text(
        "FECHA_TOMA,PROV,NOMBRE_PRODUCTO,VALOR_EQUIVALENCIA,PRECIO1,PRECIO_KILO\n"
        "5/30/2022,AZUAY,Limón Sutil,100,25,0.55\n",
        encoding="utf-8-sig",
    )
    datos = leer_reportes([historico, nuevo])
    assert list(datos.FECHA_TOMA) == [pd.Timestamp("2020-03-05"), pd.Timestamp("2022-05-30")]
    assert set(datos.NOMBRE_PRODUCTO) == {"Limón Sutil"}


def test_con_varios_anios_la_subida_de_precios_no_parece_temporada():
    fechas = pd.date_range("2012-01-15", periods=96, freq="MS")
    reporte = pd.DataFrame(
        {
            "FECHA_TOMA": fechas,
            "PROV": "AZUAY",
            "NOMBRE_PRODUCTO": "Yuca",
            "PRECIO_KILO": [(1 + i / 96) * (1.3 if f.month == 4 else 1.0) for i, f in enumerate(fechas)],
        }
    )
    meses = precios_por_mes(reporte, ("AZUAY",), "Yuca")
    assert meses[4] == pytest.approx(1.27, abs=0.05)
    assert meses[1] == pytest.approx(meses[12], abs=0.05)
