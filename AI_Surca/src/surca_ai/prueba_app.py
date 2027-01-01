"""Escribe en la app los datos del apartado «Probar la IA» (SIMULADOS).

Uso, desde la carpeta AI_Surca (con PYTHONPATH=src):
    python -m surca_ai.prueba_app

Por cada producto de Loja guarda las últimas semanas simuladas, lo que el
modelo habría estimado para las semanas de prueba (que no vio al entrenarse),
su estimación de las 2 semanas siguientes y cuánto suele equivocarse.
"""

from pathlib import Path

import numpy as np
import pandas as pd

from surca_ai.constantes import SEMANAS_A_ESTIMAR
from surca_ai.data.simular import RUTA_PEDIDOS
from surca_ai.estimar import entrenar_modelos, estimar_serie, inicio_de_semana
from surca_ai.evaluar_simulado import SEPARADOR, resumir_por_semana
from surca_ai.features.construir import construir_caracteristicas
from surca_ai.models.regresion import entrenar

DESTINO = (
    Path(__file__).resolve().parents[3]
    / "Frontend_Surca" / "lib" / "data" / "prueba_ia_simulada.dart"
)
LIBRA_EN_KG = 0.453592
SEMANAS_EN_PANTALLA = 12


def preparar(datos: pd.DataFrame, lugar: str = "Loja") -> list[dict]:
    """Un diccionario por producto, en libras."""
    modelos, resultados = entrenar_modelos(datos)
    # Para comprobar el acierto, un modelo que solo vio la parte de entrenamiento.
    car = construir_caracteristicas(datos, 1)
    comprobador = entrenar(car[car.split == "train"], 1, resultados[0]["modelo_elegido"])
    prueba = car[car.split == "test"].assign(estimado=lambda f: np.maximum(0, comprobador.estimar(f)))

    salida = []
    for familia, serie in datos[datos.familia.str.startswith(lugar + SEPARADOR)].groupby("familia"):
        serie = serie.sort_values("semana")
        recientes = serie.tail(SEMANAS_EN_PANTALLA)
        propias = prueba[prueba.familia == familia].set_index("semana")
        valores = serie.ventas_semana.tolist()
        ultima = serie.semana.max().date()
        futuras = []
        for horizonte in range(1, SEMANAS_A_ESTIMAR + 1):
            semana = inicio_de_semana(ultima + pd.Timedelta(weeks=horizonte))
            estimado = estimar_serie(modelos[horizonte], familia, valores, semana)
            futuras.append((semana, round(estimado / LIBRA_EN_KG)))
        error = (propias.estimado - propias.ventas_semana).abs().mean() / LIBRA_EN_KG
        salida.append({
            "producto": familia.split(SEPARADOR)[1],
            "pasadas": [
                (f.semana.date(), round(f.ventas_semana / LIBRA_EN_KG),
                 round(propias.estimado[f.semana] / LIBRA_EN_KG) if f.semana in propias.index else None)
                for f in recientes.itertuples()
            ],
            "futuras": futuras,
            "error": round(float(error)),
        })
    return salida


def como_dart(productos: list[dict]) -> str:
    texto = (
        "// Generado por AI_Surca (python -m surca_ai.prueba_app). No editar a mano.\n"
        "// Datos SIMULADOS: no son pedidos reales. Cantidades en libras.\n"
        "const pruebaIa = <({\n"
        "  String producto,\n"
        "  List<({String semana, int libras, int? modelo})> pasadas,\n"
        "  List<({String semana, int libras})> futuras,\n"
        "  int error,\n"
        "})>[\n"
    )
    for p in productos:
        texto += f"  (\n    producto: '{p['producto']}',\n    pasadas: [\n"
        for semana, libras, modelo in p["pasadas"]:
            texto += f"      (semana: '{semana}', libras: {libras}, modelo: {'null' if modelo is None else modelo}),\n"
        texto += "    ],\n    futuras: [\n"
        for semana, libras in p["futuras"]:
            texto += f"      (semana: '{semana}', libras: {libras}),\n"
        texto += f"    ],\n    error: {p['error']},\n  ),\n"
    return texto + "];\n"


def main() -> None:
    pedidos = pd.read_csv(RUTA_PEDIDOS, parse_dates=["fecha"], encoding="utf-8-sig")
    DESTINO.write_text(como_dart(preparar(resumir_por_semana(pedidos))), encoding="utf-8")
    print(f"Datos simulados escritos en {DESTINO}")


if __name__ == "__main__":
    main()
