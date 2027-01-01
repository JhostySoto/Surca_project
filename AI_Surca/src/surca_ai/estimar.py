"""Estima la demanda de las próximas 2 semanas y la guarda en `estimaciones`.

Se corre una vez al día, desde la carpeta AI_Surca:
    PYTHONPATH=src python -m surca_ai.estimar            # guarda en la base
    PYTHONPATH=src python -m surca_ai.estimar --ver      # solo muestra, no guarda

El modelo se entrena con pedidos SIMULADOS. Para cada producto publicado usa:
- sus propios pedidos, si lleva al menos 8 semanas vendiendo;
- si no, la serie simulada de Loja de un producto con el mismo nombre;
- si no hay ninguna de las dos, no estima nada.
"""

import os
import sys
import unicodedata
from datetime import date, timedelta

import numpy as np
import pandas as pd

from surca_ai.constantes import AVISO_SIMULADO, REZAGOS, SEMANAS_A_ESTIMAR
from surca_ai.data.simular import RUTA_PEDIDOS
from surca_ai.evaluar import evaluar_horizonte
from surca_ai.evaluar_simulado import SEPARADOR, calendario, resumir_por_semana
from surca_ai.features.construir import columnas_rezago, construir_caracteristicas
from surca_ai.models.regresion import ModeloDemanda, entrenar

SEMANAS_DE_HISTORIA_PROPIA = 8
ORIGEN_SIMULADO = "simulados: serie de Loja"
ORIGEN_PEDIDOS = "pedidos de Surca; modelo entrenado con simulados"

# Cuántos kilos tiene cada unidad. Con otras unidades no se puede convertir.
KILOS_POR_UNIDAD = {
    "kg": 1.0, "kilo": 1.0, "kilogramo": 1.0,
    "libra": 0.453592, "lb": 0.453592,
    "arroba": 11.3398,
    "quintal": 45.3592,
}

# Otras formas de escribir los nombres de la simulación.
ALIAS = {
    "papa": "Papa Súper Chola",
    "papa chola": "Papa Súper Chola",
    "tomate": "Tomate riñón",
    "choclo": "Maíz suave choclo",
    "frejol": "Fréjol tierno",
    "arveja": "Arveja tierna",
    "haba": "Haba tierna",
    "habas": "Haba tierna",
    "verde": "Plátano verde",
    "guineo": "Banano",
}


def sin_tildes(texto: str) -> str:
    plano = unicodedata.normalize("NFD", texto.strip().lower())
    return "".join(c for c in plano if unicodedata.category(c) != "Mn")


def serie_para(nombre: str, series: list[str]) -> str | None:
    """El producto simulado que corresponde a un nombre publicado, o None."""
    conocidos = {sin_tildes(s): s for s in series}
    conocidos.update({sin_tildes(a): s for a, s in ALIAS.items() if s in series})
    return conocidos.get(sin_tildes(nombre))


def inicio_de_semana(dia: date) -> date:
    """Las semanas empiezan en domingo, igual que en la simulación."""
    return dia - timedelta(days=(dia.weekday() + 1) % 7)


def semanas_de_pedidos(pedidos: pd.DataFrame, hoy: date) -> pd.Series:
    """Unidades vendidas por semana terminada, desde el primer pedido."""
    if pedidos.empty:
        return pd.Series(dtype=float)
    fechas = pd.to_datetime(pedidos.creado_en, utc=True).dt.tz_convert("America/Guayaquil")
    semanas = pd.to_datetime([inicio_de_semana(f.date()) for f in fechas])
    suma = pedidos.cantidad.groupby(semanas).sum()
    ultima = pd.Timestamp(inicio_de_semana(hoy)) - pd.Timedelta(weeks=1)
    if suma.index.min() > ultima:
        return pd.Series(dtype=float)
    return suma.reindex(pd.date_range(suma.index.min(), ultima, freq="7D"), fill_value=0).astype(float)


def ventas_del_producto(
    producto_id: str, kilos: float | None, productos: pd.DataFrame, pedidos: pd.DataFrame
) -> pd.DataFrame:
    """Los pedidos del producto más los de su otra presentación (por ejemplo,
    quintal además de libra), pasados a la unidad del producto principal.

    Solo se convierten unidades de peso: un atado o una cubeta no pesan siempre
    lo mismo, así que esas ventas no se mezclan.
    """
    partes = [pedidos[pedidos.producto_id == producto_id]]
    if kilos:
        for otra in productos[productos.presentacion_de == producto_id].itertuples():
            kilos_otra = KILOS_POR_UNIDAD.get(sin_tildes(otra.unidad))
            suyos = pedidos[pedidos.producto_id == otra.id]
            if kilos_otra and not suyos.empty:
                partes.append(suyos.assign(cantidad=suyos.cantidad * kilos_otra / kilos))
    partes = [p for p in partes if not p.empty] or partes[:1]
    return pd.concat(partes)


def estimar_serie(
    modelo: ModeloDemanda, familia: str, valores: list[float], semana: date
) -> float:
    """Estima una semana a partir de las últimas ventas conocidas de una serie."""
    h = modelo.horizonte
    fila = pd.DataFrame(
        {"familia": [familia], **{c: [valores[-1 - i]] for i, c in enumerate(columnas_rezago(h))}}
    )
    fila = pd.concat([fila, calendario(pd.Series(pd.to_datetime([semana])))], axis=1)
    return max(0.0, float(modelo.estimar(fila)[0]))


def entrenar_modelos(datos: pd.DataFrame) -> tuple[dict[int, ModeloDemanda], list[dict]]:
    """Elige y entrena un modelo por horizonte, y devuelve MAE y RMSE de cada uno."""
    modelos, resultados = {}, []
    for horizonte in range(1, SEMANAS_A_ESTIMAR + 1):
        resultado = evaluar_horizonte(datos, horizonte)
        car = construir_caracteristicas(datos, horizonte)
        modelos[horizonte] = entrenar(car, horizonte, resultado["modelo_elegido"])
        resultados.append(resultado)
    return modelos, resultados


def calcular(
    productos: pd.DataFrame,
    pedidos: pd.DataFrame,
    datos: pd.DataFrame,
    modelos: dict[int, ModeloDemanda],
    hoy: date,
) -> list[dict]:
    """Las filas para la tabla `estimaciones`, en la unidad de cada producto."""
    loja = datos[datos.familia.str.startswith("Loja" + SEPARADOR)]
    series = {f.split(SEPARADOR)[1]: g.sort_values("semana").ventas_semana.tolist()
              for f, g in loja.groupby("familia")}
    publicados = productos[productos.activo & productos.presentacion_de.isna()]
    coincide = {p.id: serie_para(p.nombre, list(series)) for p in publicados.itertuples()}
    # La demanda de un producto en Loja se reparte entre quienes lo publican.
    publicaciones = pd.Series(list(coincide.values()), dtype=object).value_counts()

    filas = []
    for producto in publicados.itertuples():
        kilos = KILOS_POR_UNIDAD.get(sin_tildes(producto.unidad))
        propios = semanas_de_pedidos(ventas_del_producto(producto.id, kilos, productos, pedidos), hoy)
        serie = coincide[producto.id]
        if len(propios) >= SEMANAS_DE_HISTORIA_PROPIA and propios.mean() > 0:
            familia, valores = f"surca{SEPARADOR}{producto.id}", propios.tolist()
            divisor, origen = 1.0, ORIGEN_PEDIDOS
        elif serie and kilos:
            familia, valores = f"Loja{SEPARADOR}{serie}", series[serie]
            divisor, origen = kilos * publicaciones[serie], ORIGEN_SIMULADO
        else:
            continue
        for horizonte, modelo in modelos.items():
            if origen == ORIGEN_PEDIDOS:
                # Su "normal" es el promedio de lo que ha vendido.
                modelo = ModeloDemanda(
                    modelo.nombre, modelo.modelo, horizonte,
                    {**modelo.escalas, familia: float(np.mean(valores))}, modelo.columnas,
                )
            semana = inicio_de_semana(hoy) + timedelta(weeks=horizonte)
            filas.append(
                {
                    "producto_id": producto.id,
                    "semana_inicio": semana,
                    # float(): la base no entiende los números de numpy.
                    "cantidad_estimada": float(round(estimar_serie(modelo, familia, valores[-REZAGOS - SEMANAS_A_ESTIMAR:], semana) / divisor, 2)),
                    "es_simulado": True,  # el modelo siempre aprendió de datos simulados
                    "origen_datos": origen,
                }
            )
    return filas


GUARDAR = """
INSERT INTO estimaciones (producto_id, semana_inicio, cantidad_estimada, es_simulado, origen_datos)
VALUES (:producto_id, :semana_inicio, :cantidad_estimada, :es_simulado, :origen_datos)
ON CONFLICT (producto_id, semana_inicio) DO UPDATE SET
  cantidad_estimada = EXCLUDED.cantidad_estimada, es_simulado = EXCLUDED.es_simulado,
  origen_datos = EXCLUDED.origen_datos, generado_en = now()
"""


def main() -> None:
    from dotenv import load_dotenv
    from sqlalchemy import create_engine, text

    load_dotenv()
    if not RUTA_PEDIDOS.exists():
        sys.exit("Faltan los pedidos simulados: corra primero surca_ai.data.simular (ver README).")
    motor = create_engine(os.environ["DATABASE_URL"])
    datos = resumir_por_semana(pd.read_csv(RUTA_PEDIDOS, parse_dates=["fecha"], encoding="utf-8-sig"))
    modelos, resultados = entrenar_modelos(datos)

    with motor.connect() as base:
        productos = pd.read_sql(text(
            "SELECT id::text, nombre, unidad, activo, presentacion_de::text FROM productos"), base)
        pedidos = pd.read_sql(text(
            "SELECT producto_id::text, cantidad, creado_en FROM v_demanda_pedidos "
            "WHERE estado IN ('confirmado', 'entregado')"), base)

    filas = calcular(productos, pedidos, datos, modelos, date.today())
    print(AVISO_SIMULADO)
    for r in resultados:
        print(f"Semana {r['horizonte_semanas']}: modelo {r['modelo_elegido']}")
    nombres = dict(zip(productos.id, productos.nombre))
    for f in filas:
        print(f"  {nombres[f['producto_id']]}: {f['cantidad_estimada']} ({f['semana_inicio']}, {f['origen_datos']})")
    print(f"Productos sin estimación: {int((productos.activo & productos.presentacion_de.isna()).sum()) - len(filas) // SEMANAS_A_ESTIMAR}")
    if "--ver" in sys.argv:
        print("No se guardó nada.")
        return
    if filas:
        with motor.begin() as base:
            base.execute(text(GUARDAR), filas)
    print(f"Estimaciones guardadas: {len(filas)}")


if __name__ == "__main__":
    main()
