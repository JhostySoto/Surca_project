"""Lee los reportes de precios mayoristas del MAG, que vienen en dos formatos."""

from pathlib import Path

import pandas as pd

# Nombres del archivo histórico (2011-2021) y su equivalente en el de 2022.
_HISTORICO = {
    "fecha_toma": "FECHA_TOMA",
    "provincia": "PROV",
    "nombre_producto": "NOMBRE_PRODUCTO",
    "cantidad": "VALOR_EQUIVALENCIA",  # libras que trae la presentación
    "precio_presentacion": "PRECIO1",
    "precio_kilo": "PRECIO_KILO",
}
COLUMNAS = list(_HISTORICO.values())


def leer_reporte(ruta: Path | str) -> pd.DataFrame:
    with open(ruta, "rb") as archivo:
        cabecera = archivo.readline()
    if b";" in cabecera:  # histórico: punto y coma, latin-1, fechas año-mes-día
        datos = pd.read_csv(ruta, sep=";", encoding="latin-1").rename(columns=_HISTORICO)
        formato = "%Y-%m-%d %H:%M:%S.%f"
    else:
        datos = pd.read_csv(ruta, encoding="utf-8-sig")
        formato = "%m/%d/%Y"
    datos = datos[COLUMNAS].copy()
    datos["FECHA_TOMA"] = pd.to_datetime(datos.FECHA_TOMA, format=formato)
    return datos


def leer_reportes(rutas: list[Path | str]) -> pd.DataFrame:
    return pd.concat([leer_reporte(r) for r in rutas], ignore_index=True)
