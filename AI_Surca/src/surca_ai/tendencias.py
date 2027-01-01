"""Escribe en la app qué productos se esperan consumir más en Loja (SIMULADO).

Uso, desde la carpeta AI_Surca y después de `surca_ai.evaluar_simulado`:
    PYTHONPATH=src python -m surca_ai.tendencias
"""

from pathlib import Path

import pandas as pd

from surca_ai.data.simular import PRODUCTOS
from surca_ai.evaluar import CARPETA_REPORTES

DESTINO = (
    Path(__file__).resolve().parents[3]
    / "Frontend_Surca" / "lib" / "data" / "consumo_loja_simulado.dart"
)
LIBRA_EN_KG = 0.453592
CAMBIO_QUE_SE_NOTA = 0.10  # menos de 10 % se considera igual


def tendencias(estimaciones: pd.DataFrame, lugar: str = "Loja") -> list[tuple[str, int, int]]:
    """(producto, libras en 2 semanas, 1 sube / 0 igual / -1 baja), de mayor a menor."""
    filas = []
    propias = estimaciones[estimaciones.lugar == lugar]
    for f in propias.sort_values("kg_estimados_proximas_2_semanas", ascending=False).itertuples():
        antes = f.kg_ultimas_4_semanas / 2
        cambio = f.kg_estimados_proximas_2_semanas / antes - 1 if antes else 0.0
        rumbo = 0 if abs(cambio) < CAMBIO_QUE_SE_NOTA else (1 if cambio > 0 else -1)
        filas.append((f.producto, round(f.kg_estimados_proximas_2_semanas / LIBRA_EN_KG), rumbo))
    return filas


def main() -> None:
    estimaciones = pd.read_csv(CARPETA_REPORTES / "estimaciones_simuladas.csv", encoding="utf-8-sig")
    lineas = "".join(
        f"  (producto: '{p}', categoria: '{PRODUCTOS[p][1]}', "
        f"libras: {libras}, rumbo: {rumbo}),\n"
        for p, libras, rumbo in tendencias(estimaciones)
    )
    DESTINO.write_text(
        "// Generado por AI_Surca (python -m surca_ai.tendencias). No editar a mano.\n"
        "// Datos SIMULADOS: no son pedidos reales.\n"
        "const consumoLoja =\n"
        "    <({String producto, String categoria, int libras, int rumbo})>[\n"
        f"{lineas}];\n",
        encoding="utf-8",
    )
    print(f"Datos simulados escritos en {DESTINO}")


if __name__ == "__main__":
    main()
