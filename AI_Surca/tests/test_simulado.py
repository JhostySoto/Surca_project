from surca_ai.data.simular import LUGARES, PRODUCTOS, simular_pedidos
from surca_ai.evaluar_simulado import estimar_futuro, resumir_por_semana

PRECIOS = {(lugar, producto): (0.5, "PRUEBA") for lugar in LUGARES for producto in PRODUCTOS}


def test_todo_pedido_queda_marcado_como_simulado():
    pedidos = simular_pedidos(PRECIOS, semanas=12)
    assert pedidos.es_simulado.all()
    assert pedidos.pedido_id.is_unique
    assert (pedidos.cantidad_kg > 0).all()
    assert set(pedidos.lugar) == set(LUGARES)


def test_con_la_misma_semilla_salen_los_mismos_pedidos():
    assert simular_pedidos(PRECIOS, semanas=3).equals(simular_pedidos(PRECIOS, semanas=3))


def test_el_resumen_semanal_no_pierde_kilos_y_se_estima_cada_serie():
    pedidos = simular_pedidos(PRECIOS, semanas=20)
    datos = resumir_por_semana(pedidos)
    assert datos.ventas_semana.sum() == pedidos.cantidad_kg.sum()
    assert datos.semana.nunique() == 20
    elegido = "Regresión lineal (Ridge)"
    estimaciones = estimar_futuro(datos, {1: elegido, 2: elegido})
    assert len(estimaciones) == len(LUGARES) * len(PRODUCTOS)
    assert estimaciones.kg_estimados_proximas_2_semanas.notna().all()
    assert estimaciones.es_simulado.all()
