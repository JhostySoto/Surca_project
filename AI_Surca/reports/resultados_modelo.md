# Resultados del modelo de demanda

> Datos públicos de Kaggle (ventas de supermercados): no son pedidos de Surca.

### Estimar 1 semana(s) adelante (110 filas de prueba)

| Método | MAE | RMSE | Error % |
|---|---:|---:|---:|
| Última semana | 382.8 | 610.0 | 8.5 |
| Promedio de semanas anteriores (línea base) | 280.5 | 440.9 | 6.9 |
| Regresión lineal (Ridge) | 267.6 | 418.9 | 7.2 |
| Bosque aleatorio | 260.8 | 424.4 | 6.1 |
| Gradient boosting | 254.0 | 416.4 | 6.1 |

Modelo elegido con la validación: **Gradient boosting**.

### Estimar 2 semana(s) adelante (110 filas de prueba)

| Método | MAE | RMSE | Error % |
|---|---:|---:|---:|
| Última semana | 353.2 | 572.0 | 8.9 |
| Promedio de semanas anteriores (línea base) | 286.8 | 436.3 | 7.1 |
| Regresión lineal (Ridge) | 261.9 | 401.5 | 7.5 |
| Bosque aleatorio | 258.4 | 394.9 | 6.9 |
| Gradient boosting | 252.9 | 395.4 | 6.8 |

Modelo elegido con la validación: **Regresión lineal (Ridge)**.
