"""Genera pedidos SIMULADOS de varios lugares del Ecuador.

Uso, desde la carpeta AI_Surca (con PYTHONPATH=src):
    python -m surca_ai.data.simular ruta/al/reporte_precios_mag.csv

Combina dos fuentes (ver `combinar.py`): del reporte del MAG salen el precio y
su cambio por mes; de los datos públicos de Kaggle, los meses fuertes y los
feriados. Las cantidades, los pedidos, los compradores, los productores, la
elasticidad y el recargo sobre el precio mayorista son inventados.
"""

import sys
from pathlib import Path

import numpy as np
import pandas as pd

from surca_ai.data.cargar import cargar_dataset
from surca_ai.data.combinar import (
    ELASTICIDAD_SUPUESTA,
    Temporadas,
    precios_por_mes,
    temporadas_publicas,
)
from surca_ai.data.feriados import dias_feriado
from surca_ai.data.precios import leer_reportes

RUTA_PEDIDOS = Path(__file__).resolve().parents[3] / "data" / "raw" / "pedidos_simulados.csv"

SEMILLA = 0
SEMANAS = 104
ESCALA = 0.25  # volumen de una plataforma pequeña (supuesto)
PRIMERA_SEMANA = "2024-12-01"
RECARGO_SIMULADO = 1.4  # supuesto: precio de venta frente al mayorista
LIBRA_EN_KG = 0.453592

# Lugar: (provincias del MAG que dan el precio, tamaño relativo del mercado).
# El reporte no tiene datos de Loja, así que usa las provincias vecinas.
LUGARES = {
    "Loja": (("AZUAY", "EL ORO"), 1.0),
    "Cuenca": (("AZUAY",), 1.4),
    "Machala": (("EL ORO",), 0.9),
    "Guayaquil": (("GUAYAS",), 2.2),
    "Quito": (("PICHINCHA",), 2.0),
    "Ambato": (("TUNGURAHUA",), 1.0),
    "Riobamba": (("CHIMBORAZO",), 0.8),
    "Ibarra": (("IMBABURA",), 0.8),
    "Portoviejo": (("MANABÍ",), 0.8),
}

# Producto: (nombre en el MAG, categoría, kg por semana, kg por pedido).
PRODUCTOS = {
    "Papa Súper Chola": ("Papa Súper Chola", "Tubérculos", 220, 8.0),
    "Yuca": ("Yuca", "Tubérculos", 90, 4.0),
    "Tomate riñón": ("Tomate Riñón de Invernadero", "Hortalizas", 150, 3.0),
    "Cebolla colorada": ("Cebolla Colorada Nacional Seca", "Hortalizas", 120, 3.0),
    "Zanahoria": ("Zanahoria Amarilla", "Hortalizas", 80, 2.5),
    "Plátano verde": ("Plátano Barraganete Verde", "Frutas", 140, 5.0),
    "Banano": ("Banano (Guineo)", "Frutas", 110, 4.0),
    "Naranja": ("Naranja", "Frutas", 100, 5.0),
    "Mora": ("Mora de Castilla", "Frutas", 45, 1.5),
    # Cultivos de la tabla de Loja 2025 (INEC, ESPAC) que tienen precio en el MAG.
    "Maíz suave choclo": ("Maíz Suave Choclo", "Cereales", 90, 4.0),
    "Maíz duro choclo": ("Maíz Duro Choclo", "Cereales", 50, 4.0),
    "Fréjol tierno": ("Fréjol Tierno en Vaina Cargabello", "Leguminosas", 55, 2.0),
    "Arveja tierna": ("Arveja Tierna en Vaina-Quantum", "Leguminosas", 55, 1.5),
    "Haba tierna": ("Haba Tierna en Vaina", "Leguminosas", 45, 2.0),
    "Maracuyá": ("Maracuyá", "Frutas", 60, 2.5),
    "Limón": ("Limón Sutil", "Frutas", 80, 2.0),
    "Cebolla blanca": ("Cebolla Blanca en Rama", "Hortalizas", 70, 1.5),
}
MESES_PRECIO_ACTUAL = 24  # el precio base sale de los últimos meses del reporte


def limpiar_reporte(reporte: pd.DataFrame) -> pd.DataFrame:
    """Descarta los registros donde el precio por kilo no cuadra."""
    calculado = reporte.PRECIO1 / (reporte.VALOR_EQUIVALENCIA * LIBRA_EN_KG)
    diferencia = (calculado - reporte.PRECIO_KILO).abs()
    return reporte[(diferencia <= 0.02) | (diferencia <= 0.05 * reporte.PRECIO_KILO)]


def precios_de_referencia(reporte: pd.DataFrame) -> dict[tuple[str, str], tuple[float, str]]:
    """Precio mayorista mediano por lugar y producto, y de dónde salió."""
    reporte = limpiar_reporte(reporte)
    fecha = pd.to_datetime(reporte.FECHA_TOMA, format="%m/%d/%Y")
    reporte = reporte[fecha > fecha.max() - pd.DateOffset(months=MESES_PRECIO_ACTUAL)]
    precios = {}
    for lugar, (provincias, _) in LUGARES.items():
        for producto, (nombre_mag, *_) in PRODUCTOS.items():
            todos = reporte[reporte.NOMBRE_PRODUCTO == nombre_mag]
            if todos.empty:
                raise ValueError(f"El reporte no tiene precios de {nombre_mag}")
            cercanos = todos[todos.PROV.isin(provincias)]
            usados = cercanos if not cercanos.empty else todos
            origen = " y ".join(provincias) if not cercanos.empty else "NACIONAL"
            precios[lugar, producto] = (float(usados.PRECIO_KILO.median()), origen)
    return precios


def cambios_de_precio(reporte: pd.DataFrame) -> dict[tuple[str, str], dict[int, float]]:
    reporte = limpiar_reporte(reporte)
    return {
        (lugar, producto): precios_por_mes(reporte, provincias, nombre_mag)
        for lugar, (provincias, _) in LUGARES.items()
        for producto, (nombre_mag, *_) in PRODUCTOS.items()
    }


def simular_pedidos(
    precios: dict[tuple[str, str], tuple[float, str]],
    semanas: int = SEMANAS,
    semilla: int = SEMILLA,
    temporadas: Temporadas | None = None,
    precio_mes: dict[tuple[str, str], dict[int, float]] | None = None,
) -> pd.DataFrame:
    """Un renglón por pedido. Todo lo que devuelve es simulado."""
    azar = np.random.default_rng(semilla)
    inicios = pd.date_range(PRIMERA_SEMANA, periods=semanas, freq="7D")
    partes = []
    for lugar, (_, tamano) in LUGARES.items():
        for producto, (_, categoria, kg_semana, kg_pedido) in PRODUCTOS.items():
            fase = azar.uniform(0, 2 * np.pi)
            amplitud = azar.uniform(0.10, 0.35)
            crecimiento = azar.uniform(-0.05, 0.25)
            gusto = azar.uniform(0.7, 1.3)
            ruido = 0.0
            precio, origen = precios[lugar, producto]
            for i, inicio in enumerate(inicios):
                ruido = 0.6 * ruido + azar.normal(0, 0.10)  # rachas de varias semanas
                onda = amplitud * np.sin(2 * np.pi * i / 52 + fase)
                if temporadas is None:
                    temporada = 1 + onda
                    fiestas = 1.2 if inicio.month == 12 else 1.0
                else:
                    # La forma del año viene de Kaggle; queda poca variación propia.
                    temporada = temporadas.por_mes[inicio.month] * (1 + 0.4 * onda)
                    fiestas = temporadas.feriado if dias_feriado(inicio) else 1.0
                cambio = precio_mes[lugar, producto][inicio.month] if precio_mes else 1.0
                fiestas *= cambio**ELASTICIDAD_SUPUESTA
                esperado = (
                    kg_semana * ESCALA * tamano * gusto * temporada * fiestas
                    * (1 + crecimiento * i / semanas) * np.exp(ruido)
                )
                n = max(1, azar.poisson(esperado / kg_pedido))
                kilos = np.maximum(0.5, np.round(azar.gamma(3, kg_pedido / 3, n) * 2) / 2)
                venta = np.round(precio * cambio * RECARGO_SIMULADO * azar.normal(1, 0.04, n), 2)
                partes.append(
                    pd.DataFrame(
                        {
                            "fecha": inicio + pd.to_timedelta(azar.integers(0, 7, n), unit="D"),
                            "lugar": lugar,
                            "producto": producto,
                            "categoria": categoria,
                            "cantidad_kg": kilos,
                            "precio_kg_usd": venta,
                            "total_usd": np.round(kilos * venta, 2),
                            "comprador_id": [f"comprador_sim_{c:04d}" for c in azar.integers(1, 1501, n)],
                            "productor_id": [f"productor_sim_{lugar}_{p}" for p in azar.integers(1, 7, n)],
                            "referencia_precio": origen,
                        }
                    )
                )
    pedidos = pd.concat(partes).sort_values("fecha", kind="stable").reset_index(drop=True)
    pedidos.insert(0, "pedido_id", [f"sim-{i:07d}" for i in range(1, len(pedidos) + 1)])
    pedidos["es_simulado"] = True
    return pedidos


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit("Indique uno o más reportes de precios del MAG (.csv)")
    reporte = leer_reportes(sys.argv[1:])
    publicos = cargar_dataset()
    pedidos = simular_pedidos(
        precios_de_referencia(reporte),
        temporadas=temporadas_publicas(publicos),
        precio_mes=cambios_de_precio(reporte),
    )
    RUTA_PEDIDOS.parent.mkdir(parents=True, exist_ok=True)
    pedidos.to_csv(RUTA_PEDIDOS, index=False, encoding="utf-8-sig")
    print(f"Datos SIMULADOS: {len(pedidos)} pedidos en {RUTA_PEDIDOS}")


if __name__ == "__main__":
    main()
